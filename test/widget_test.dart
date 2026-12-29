import 'package:flutter_test/flutter_test.dart';
import 'package:mushaf_altilawah/data/quran_data.dart';
import 'package:mushaf_altilawah/data/reciters_data.dart';

void main() {
  test('Mushaf metadata matches page 301 (Al-Kahf)', () {
    final meta = pageMeta(301);
    expect(meta.surah, 18);
    expect(meta.ayah, 62);
    expect(meta.juz, 15);
    expect(surahByNumber(meta.surah).name, 'الكهف');
  });

  test('Arabic digits helper converts numbers properly', () {
    expect(toArabicDigits(301), '٣٠١');
    expect(toArabicDigits(604), '٦٠٤');
  });

  test('Reciter audio URL builds valid EveryAyah path', () {
    final reciter = reciterById('Saad-AlGhamdi');
    expect(
      reciter.audioUrl(18, 62),
      'https://everyayah.com/data/Ghamadi_40kbps/018062.mp3',
    );
  });
}
