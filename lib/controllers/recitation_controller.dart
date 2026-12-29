import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../data/reciters_data.dart';
import '../services/quran_api_service.dart';

class RecitationController extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<void>? _completeSub;
  StreamSubscription<PlayerState>? _stateSub;

  ReciterInfo _reciter;
  int _loadedPage = 0;
  List<AyahItem> _pageAyahs = [];
  int _currentIndex = 0;
  bool _isLoading = false;
  bool _isPlaying = false;
  String? _error;

  // Memorization (Tahfiz) / Single-Ayah repeat range
  bool _memorizationMode = false;
  int _rangeStart = 0;
  int _rangeEnd = 0;
  int _repeatTarget = 1;
  int _currentRepeat = 1;

  // Interactive multi-tap ayah repeat state (e.g., 3 taps -> repeat 3 times)
  Timer? _tapDebounceTimer;
  int? _pendingTapPage;
  int? _pendingTapIndex;
  int _pendingTapCount = 0;
  static const Duration tapWindow = Duration(milliseconds: 900);

  void Function(int nextPage)? onPageComplete;

  RecitationController({required ReciterInfo initialReciter})
      : _reciter = initialReciter {
    _completeSub = _player.onPlayerComplete.listen((_) => _handleAyahComplete());
    _stateSub = _player.onPlayerStateChanged.listen((state) {
      final playing = state == PlayerState.playing;
      if (_isPlaying != playing) {
        _isPlaying = playing;
        notifyListeners();
      }
    });
  }

  ReciterInfo get reciter => _reciter;
  int get loadedPage => _loadedPage;
  List<AyahItem> get pageAyahs => _pageAyahs;
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;
  bool get isPlaying => _isPlaying;
  String? get error => _error;
  bool get memorizationMode => _memorizationMode;
  int get rangeStart => _rangeStart;
  int get rangeEnd => _rangeEnd;
  int get repeatTarget => _repeatTarget;
  int get currentRepeat => _currentRepeat;
  int? get pendingTapPage => _pendingTapPage;
  int? get pendingTapIndex => _pendingTapIndex;
  int get pendingTapCount => _pendingTapCount;
  bool get hasPendingTap => _pendingTapCount > 0 && _pendingTapIndex != null;
  bool get isSingleAyahRepeat =>
      _memorizationMode && _rangeStart == _rangeEnd;

  AyahItem? get currentAyah {
    if (_pageAyahs.isEmpty || _currentIndex < 0 || _currentIndex >= _pageAyahs.length) {
      return null;
    }
    return _pageAyahs[_currentIndex];
  }

  Future<void> setReciter(ReciterInfo reciter) async {
    _reciter = reciter;
    _error = null;
    notifyListeners();
    if (_isPlaying && currentAyah != null) {
      await _playCurrentAyah();
    }
  }

  Future<List<AyahItem>> ensurePageLoaded(int page, {bool resetIndex = true}) async {
    if (_loadedPage == page && _pageAyahs.isNotEmpty) {
      return _pageAyahs;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final ayahs = await QuranApiService.fetchPageAyahs(page);
      _loadedPage = page;
      _pageAyahs = ayahs;
      if (_pendingTapPage != null && _pendingTapPage != page) {
        _tapDebounceTimer?.cancel();
        _pendingTapPage = null;
        _pendingTapIndex = null;
        _pendingTapCount = 0;
      }
      if (resetIndex || _currentIndex >= ayahs.length) {
        _currentIndex = 0;
      }
      _memorizationMode = false;
      _rangeStart = 0;
      _rangeEnd = ayahs.isEmpty ? 0 : ayahs.length - 1;
      _currentRepeat = 1;
      return ayahs;
    } catch (_) {
      _error = 'تعذر تحميل قائمة آيات الصفحة';
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> togglePlayForPage(int page) async {
    _error = null;
    if (_isPlaying && _loadedPage == page) {
      await pause();
      return;
    }
    if (!_isPlaying && _loadedPage == page && _pageAyahs.isNotEmpty) {
      if (_player.state == PlayerState.paused) {
        await _player.resume();
        return;
      }
      await _playCurrentAyah();
      return;
    }
    final ayahs = await ensurePageLoaded(page, resetIndex: true);
    if (ayahs.isNotEmpty) {
      await _playCurrentAyah();
    }
  }

  Future<void> startMemorization({
    required int page,
    required int startIndex,
    required int endIndex,
    required int repeatCount,
  }) async {
    final ayahs = await ensurePageLoaded(page, resetIndex: false);
    if (ayahs.isEmpty) return;

    _rangeStart = startIndex.clamp(0, ayahs.length - 1);
    _rangeEnd = endIndex.clamp(_rangeStart, ayahs.length - 1);
    _repeatTarget = repeatCount.clamp(1, 20);
    _currentRepeat = 1;
    _memorizationMode = true;
    _currentIndex = _rangeStart;
    notifyListeners();
    await _playCurrentAyah();
  }

  /// Registers a tap on an ayah. Multiple quick taps within [tapWindow]
  /// queue that exact repeat count (e.g., 3 taps -> plays 3 times in a row).
  Future<void> registerAyahTap({
    required int page,
    required int ayahIndex,
  }) async {
    _tapDebounceTimer?.cancel();

    if (_pendingTapPage == page && _pendingTapIndex == ayahIndex) {
      _pendingTapCount = (_pendingTapCount + 1).clamp(1, 20);
    } else {
      _pendingTapPage = page;
      _pendingTapIndex = ayahIndex;
      _pendingTapCount = 1;
    }
    notifyListeners();

    final targetPage = page;
    final targetIndex = ayahIndex;
    _tapDebounceTimer = Timer(tapWindow, () async {
      final count = _pendingTapCount;
      _pendingTapPage = null;
      _pendingTapIndex = null;
      _pendingTapCount = 0;
      notifyListeners();
      if (count > 0) {
        await playSingleAyahRepeated(
          page: targetPage,
          ayahIndex: targetIndex,
          repeatCount: count,
        );
      }
    });
  }

  Future<void> playSingleAyahRepeated({
    required int page,
    required int ayahIndex,
    required int repeatCount,
  }) async {
    await startMemorization(
      page: page,
      startIndex: ayahIndex,
      endIndex: ayahIndex,
      repeatCount: repeatCount,
    );
  }

  void addOneMoreRepeat() {
    if (_memorizationMode && _repeatTarget < 20) {
      _repeatTarget++;
      notifyListeners();
    }
  }

  void cancelMemorization() {
    _tapDebounceTimer?.cancel();
    _pendingTapPage = null;
    _pendingTapIndex = null;
    _pendingTapCount = 0;
    _memorizationMode = false;
    _currentRepeat = 1;
    notifyListeners();
  }

  Future<void> pause() async {
    await _player.pause();
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> stop() async {
    _tapDebounceTimer?.cancel();
    _pendingTapPage = null;
    _pendingTapIndex = null;
    _pendingTapCount = 0;
    await _player.stop();
    _isPlaying = false;
    _currentIndex = 0;
    _memorizationMode = false;
    _currentRepeat = 1;
    notifyListeners();
  }

  Future<void> nextAyah(int page) async {
    cancelMemorization();
    if (_loadedPage != page || _pageAyahs.isEmpty) {
      await ensurePageLoaded(page, resetIndex: true);
      if (_pageAyahs.isEmpty) return;
    }
    if (_currentIndex + 1 < _pageAyahs.length) {
      _currentIndex++;
      await _playCurrentAyah();
    } else if (page < 604) {
      onPageComplete?.call(page + 1);
      final nextAyahs = await ensurePageLoaded(page + 1, resetIndex: true);
      if (nextAyahs.isNotEmpty) {
        await _playCurrentAyah();
      }
    }
  }

  Future<void> previousAyah(int page) async {
    cancelMemorization();
    if (_loadedPage != page || _pageAyahs.isEmpty) {
      await ensurePageLoaded(page, resetIndex: true);
      if (_pageAyahs.isEmpty) return;
    }
    if (_currentIndex > 0) {
      _currentIndex--;
      await _playCurrentAyah();
    } else if (page > 1) {
      onPageComplete?.call(page - 1);
      final prevAyahs = await ensurePageLoaded(page - 1, resetIndex: false);
      if (prevAyahs.isNotEmpty) {
        _currentIndex = prevAyahs.length - 1;
        await _playCurrentAyah();
      }
    }
  }

  Future<void> _playCurrentAyah() async {
    final ayah = currentAyah;
    if (ayah == null) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _player.stop();
      final url = _reciter.audioUrl(ayah.surahNumber, ayah.numberInSurah);
      await _player.play(UrlSource(url));
      _isPlaying = true;
    } catch (_) {
      _isPlaying = false;
      _error = 'تعذر تشغيل التلاوة حالياً';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _handleAyahComplete() async {
    if (_pageAyahs.isEmpty) return;

    if (_memorizationMode) {
      if (_currentIndex < _rangeEnd) {
        _currentIndex++;
        await _playCurrentAyah();
        return;
      }
      if (_currentRepeat < _repeatTarget) {
        _currentRepeat++;
        _currentIndex = _rangeStart;
        notifyListeners();
        await _playCurrentAyah();
        return;
      }
      // Finished all repeats
      _memorizationMode = false;
      _isPlaying = false;
      _currentRepeat = 1;
      notifyListeners();
      return;
    }

    if (_currentIndex + 1 < _pageAyahs.length) {
      _currentIndex++;
      await _playCurrentAyah();
    } else if (_loadedPage < 604) {
      final nextPage = _loadedPage + 1;
      onPageComplete?.call(nextPage);
      final nextAyahs = await ensurePageLoaded(nextPage, resetIndex: true);
      if (nextAyahs.isNotEmpty) {
        await _playCurrentAyah();
      }
    } else {
      _isPlaying = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _tapDebounceTimer?.cancel();
    _completeSub?.cancel();
    _stateSub?.cancel();
    _player.dispose();
    super.dispose();
  }
}
