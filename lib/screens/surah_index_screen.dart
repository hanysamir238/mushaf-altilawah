import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/quran_data.dart';
import '../theme/app_theme.dart';
import '../widgets/ornaments.dart';

class SurahIndexScreen extends StatefulWidget {
  final ReadingMode mode;
  final int currentPage;
  final ValueChanged<int> onOpenPage;

  const SurahIndexScreen({
    super.key,
    required this.mode,
    required this.currentPage,
    required this.onOpenPage,
  });

  @override
  State<SurahIndexScreen> createState() => _SurahIndexScreenState();
}

class _SurahIndexScreenState extends State<SurahIndexScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int _filter = 0; // 0 = all, 1 = meccan, 2 = medinan

  String _normalize(String input) {
    return input
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .trim();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.mode == ReadingMode.dark;
    final accent = isDark ? AppColors.gold : AppColors.tealPrimary;
    final q = _normalize(_query);

    final filtered = kSurahs.where((s) {
      if (_filter == 1 && !s.isMeccan) return false;
      if (_filter == 2 && s.isMeccan) return false;
      if (q.isEmpty) return true;
      return _normalize(s.searchName).contains(q) ||
          s.number.toString() == q ||
          toArabicDigits(s.number) == q;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'فهرس السور',
                              style: GoogleFonts.cairo(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textFor(widget.mode),
                              ),
                            ),
                            Text(
                              '١١٤ سورة • مصحف معلم التجويد المفسر',
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                color: AppTheme.mutedTextFor(widget.mode),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${toArabicDigits(filtered.length)} سورة',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم السورة أو رقمها...',
                      hintStyle: GoogleFonts.cairo(
                        fontSize: 14,
                        color: AppTheme.mutedTextFor(widget.mode),
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppTheme.mutedTextFor(widget.mode),
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            )
                          : null,
                      filled: true,
                      fillColor: isDark
                          ? AppColors.nightCard
                          : AppTheme.surfaceFor(widget.mode),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: AppTheme.borderFor(widget.mode),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: AppTheme.borderFor(widget.mode),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: accent, width: 1.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _FilterPill(
                        label: 'الكل',
                        selected: _filter == 0,
                        mode: widget.mode,
                        onTap: () => setState(() => _filter = 0),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: 'مكية',
                        selected: _filter == 1,
                        mode: widget.mode,
                        onTap: () => setState(() => _filter = 1),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: 'مدنية',
                        selected: _filter == 2,
                        mode: widget.mode,
                        onTap: () => setState(() => _filter = 2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, index) {
                  final surah = filtered[index];
                  final currentSurah = pageMeta(widget.currentPage).surah;
                  final isCurrent = currentSurah == surah.number;

                  return Material(
                    color: isCurrent
                        ? accent.withValues(alpha: isDark ? 0.16 : 0.08)
                        : (isDark
                            ? AppColors.nightCard
                            : AppTheme.surfaceFor(widget.mode)),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => widget.onOpenPage(surah.startPage),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isCurrent
                                ? accent.withValues(alpha: 0.5)
                                : AppTheme.borderFor(widget.mode),
                          ),
                        ),
                        child: Row(
                          children: [
                            IslamicStarBadge(
                              label: toArabicDigits(surah.number),
                              size: 42,
                              color: accent,
                              textColor: accent,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'سورة ${surah.name}',
                                    style: GoogleFonts.amiri(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                      color: isCurrent
                                          ? accent
                                          : AppTheme.textFor(widget.mode),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${surah.isMeccan ? "مكية" : "مدنية"} • ${toArabicDigits(surah.ayahCount)} آية',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      color: AppTheme.mutedTextFor(widget.mode),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'ص ${toArabicDigits(surah.startPage)}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                                Text(
                                  'ج ${toArabicDigits(pageMeta(surah.startPage).juz)}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    color: AppTheme.mutedTextFor(widget.mode),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final ReadingMode mode;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.mode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = mode == ReadingMode.dark;
    final accent = isDark ? AppColors.gold : AppColors.tealPrimary;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? accent
              : (isDark ? AppColors.nightCard : AppTheme.surfaceFor(mode)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accent : AppTheme.borderFor(mode),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected
                ? (isDark ? AppColors.nightBg : Colors.white)
                : AppTheme.mutedTextFor(mode),
          ),
        ),
      ),
    );
  }
}
