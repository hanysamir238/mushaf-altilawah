import 'dart:convert';
import 'package:http/http.dart' as http;

class AyahItem {
  final int surahNumber;
  final String surahName;
  final int numberInSurah;
  final String text;
  final int juz;

  const AyahItem({
    required this.surahNumber,
    required this.surahName,
    required this.numberInSurah,
    required this.text,
    required this.juz,
  });

  String get key => '$surahNumber:$numberInSurah';
}

class TafsirItem {
  final int surahNumber;
  final String surahName;
  final int numberInSurah;
  final String ayahText;
  final String tafsirText;

  const TafsirItem({
    required this.surahNumber,
    required this.surahName,
    required this.numberInSurah,
    required this.ayahText,
    required this.tafsirText,
  });
}

class QuranApiService {
  static final Map<int, List<AyahItem>> _pageAyahCache = {};
  static final Map<int, List<TafsirItem>> _pageTafsirCache = {};

  /// Returns the direct Mushaf page image URL from dar-elfajr.com.
  /// On Android/iOS, CachedNetworkImage caches pages offline.
  /// On Web (including GitHub Pages), a native HTML <img> element loads
  /// the image directly without requiring CORS headers or a proxy server.
  static String pageImageUrl(int page) {
    final safePage = page.clamp(1, 604);
    return 'https://m2.dar-elfajr.com/public/mushaf/$safePage.jpg';
  }

  /// Original source URL on dar-elfajr.com for reference/fallback.
  static String directSourceImageUrl(int page) {
    final safePage = page.clamp(1, 604);
    return 'https://m2.dar-elfajr.com/public/mushaf/$safePage.jpg';
  }

  static Future<List<AyahItem>> fetchPageAyahs(int page) async {
    final safePage = page.clamp(1, 604);
    if (_pageAyahCache.containsKey(safePage)) {
      return _pageAyahCache[safePage]!;
    }

    final uri = Uri.parse(
      'https://api.alquran.cloud/v1/page/$safePage/quran-uthmani',
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل آيات الصفحة ($safePage)');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final rawAyahs = (decoded['data']?['ayahs'] as List<dynamic>? ?? []);
    final items = rawAyahs.map((raw) {
      final map = raw as Map<String, dynamic>;
      final surah = map['surah'] as Map<String, dynamic>;
      return AyahItem(
        surahNumber: (surah['number'] as num).toInt(),
        surahName: (surah['name'] as String? ?? '').trim(),
        numberInSurah: (map['numberInSurah'] as num).toInt(),
        text: (map['text'] as String? ?? '').trim(),
        juz: (map['juz'] as num?)?.toInt() ?? 1,
      );
    }).toList();

    _pageAyahCache[safePage] = items;
    return items;
  }

  static Future<List<TafsirItem>> fetchPageTafsir(int page) async {
    final safePage = page.clamp(1, 604);
    if (_pageTafsirCache.containsKey(safePage)) {
      return _pageTafsirCache[safePage]!;
    }

    final results = await Future.wait([
      fetchPageAyahs(safePage),
      http
          .get(
            Uri.parse('https://api.alquran.cloud/v1/page/$safePage/ar.muyassar'),
          )
          .timeout(const Duration(seconds: 12)),
    ]);

    final ayahs = results[0] as List<AyahItem>;
    final tafsirRes = results[1] as http.Response;
    if (tafsirRes.statusCode != 200) {
      throw Exception('تعذر تحميل التفسير الميسر');
    }

    final decoded =
        jsonDecode(utf8.decode(tafsirRes.bodyBytes)) as Map<String, dynamic>;
    final rawTafsirs = (decoded['data']?['ayahs'] as List<dynamic>? ?? []);

    final items = <TafsirItem>[];
    for (var i = 0; i < ayahs.length; i++) {
      final ayah = ayahs[i];
      String tafsirText = '';
      if (i < rawTafsirs.length) {
        final tMap = rawTafsirs[i] as Map<String, dynamic>;
        tafsirText = (tMap['text'] as String? ?? '').trim();
      }
      items.add(
        TafsirItem(
          surahNumber: ayah.surahNumber,
          surahName: ayah.surahName,
          numberInSurah: ayah.numberInSurah,
          ayahText: ayah.text,
          tafsirText: tafsirText,
        ),
      );
    }

    _pageTafsirCache[safePage] = items;
    return items;
  }
}
