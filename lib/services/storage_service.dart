import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class BookmarkItem {
  final int page;
  final String label;
  final int timestamp;

  const BookmarkItem({
    required this.page,
    required this.label,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'page': page,
    'label': label,
    'timestamp': timestamp,
  };

  factory BookmarkItem.fromJson(Map<String, dynamic> json) {
    return BookmarkItem(
      page: (json['page'] as num).toInt(),
      label: json['label'] as String? ?? '',
      timestamp: (json['timestamp'] as num?)?.toInt() ?? 0,
    );
  }
}

class StorageService {
  static const _kLastPage = 'last_page';
  static const _kBookmarks = 'bookmarks';
  static const _kReciterId = 'reciter_id';
  static const _kReadingMode = 'reading_mode';
  static const _kVisitedPages = 'visited_pages';

  // Default to page 301 so the user opens right on the exact page they shared.
  static const int defaultPage = 301;

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  int getLastPage() => (_prefs.getInt(_kLastPage) ?? defaultPage).clamp(1, 604);

  Future<void> setLastPage(int page) async {
    final safePage = page.clamp(1, 604);
    await _prefs.setInt(_kLastPage, safePage);
    final visited = getVisitedPages()..add(safePage);
    await _prefs.setStringList(
      _kVisitedPages,
      visited.map((e) => e.toString()).toList(),
    );
  }

  Set<int> getVisitedPages() {
    final list = _prefs.getStringList(_kVisitedPages) ?? [];
    final out = <int>{};
    for (final s in list) {
      final v = int.tryParse(s);
      if (v != null && v >= 1 && v <= 604) out.add(v);
    }
    if (out.isEmpty) out.add(getLastPage());
    return out;
  }

  Future<void> resetProgress() async {
    await _prefs.setStringList(_kVisitedPages, [getLastPage().toString()]);
  }

  String getReciterId() => _prefs.getString(_kReciterId) ?? 'Saad-AlGhamdi';

  Future<void> setReciterId(String id) async {
    await _prefs.setString(_kReciterId, id);
  }

  ReadingMode getReadingMode() {
    final index = _prefs.getInt(_kReadingMode) ?? 0;
    return ReadingMode.values[index.clamp(0, ReadingMode.values.length - 1)];
  }

  Future<void> setReadingMode(ReadingMode mode) async {
    await _prefs.setInt(_kReadingMode, mode.index);
  }

  List<BookmarkItem> getBookmarks() {
    final raw = _prefs.getString(_kBookmarks);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => BookmarkItem.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveBookmarks(List<BookmarkItem> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_kBookmarks, encoded);
  }
}
