class ReciterInfo {
  final String id;
  final String name;
  final String subtitle;
  final String everyAyahFolder;

  const ReciterInfo({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.everyAyahFolder,
  });

  String audioUrl(int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$everyAyahFolder/$s$a.mp3';
  }
}

const List<ReciterInfo> kReciters = [
  ReciterInfo(
    id: 'Saad-AlGhamdi',
    name: 'سعد الغامدي',
    subtitle: 'حفص عن عاصم • مرتل',
    everyAyahFolder: 'Ghamadi_40kbps',
  ),
  ReciterInfo(
    id: 'Abdullrahman-Sades',
    name: 'عبد الرحمن السديس',
    subtitle: 'حفص عن عاصم • إمام الحرم المكي',
    everyAyahFolder: 'Abdurrahmaan_As-Sudais_192kbps',
  ),
  ReciterInfo(
    id: 'Maher-Almaikulai',
    name: 'ماهر المعيقلي',
    subtitle: 'حفص عن عاصم • إمام الحرم المكي',
    everyAyahFolder: 'MaherAlMuaiqly128kbps',
  ),
  ReciterInfo(
    id: 'Saud-Shream',
    name: 'سعود الشريم',
    subtitle: 'حفص عن عاصم • مرتل',
    everyAyahFolder: 'Saood_ash-Shuraym_128kbps',
  ),
  ReciterInfo(
    id: 'Mohamed-Menshawy',
    name: 'محمد صديق المنشاوي',
    subtitle: 'حفص عن عاصم • مرتل',
    everyAyahFolder: 'Minshawy_Murattal_128kbps',
  ),
  ReciterInfo(
    id: 'Mahmoud-Hossary',
    name: 'محمود خليل الحصري',
    subtitle: 'حفص عن عاصم • مرتل',
    everyAyahFolder: 'Husary_128kbps',
  ),
  ReciterInfo(
    id: 'Ali-Alhodaifi',
    name: 'علي الحذيفي',
    subtitle: 'حفص عن عاصم • إمام المسجد النبوي',
    everyAyahFolder: 'Hudhaify_128kbps',
  ),
  ReciterInfo(
    id: 'Abdullah-Basfar',
    name: 'عبد الله بصفر',
    subtitle: 'حفص عن عاصم • مرتل',
    everyAyahFolder: 'Abdullah_Basfar_192kbps',
  ),
  ReciterInfo(
    id: 'Mishary-Alafasy',
    name: 'مشاري راشد العفاسي',
    subtitle: 'حفص عن عاصم • مرتل',
    everyAyahFolder: 'Alafasy_128kbps',
  ),
];

ReciterInfo reciterById(String id) {
  return kReciters.firstWhere(
    (r) => r.id == id,
    orElse: () => kReciters.first,
  );
}
