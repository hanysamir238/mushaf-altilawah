import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/quran_data.dart';
import '../theme/app_theme.dart';
import '../widgets/ornaments.dart';

class JuzIndexScreen extends StatelessWidget {
  final ReadingMode mode;
  final int currentPage;
  final Set<int> visitedPages;
  final ValueChanged<int> onOpenPage;

  const JuzIndexScreen({
    super.key,
    required this.mode,
    required this.currentPage,
    required this.visitedPages,
    required this.onOpenPage,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = mode == ReadingMode.dark;
    final accent = isDark ? AppColors.gold : AppColors.tealPrimary;
    final currentJuz = pageMeta(currentPage).juz;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'فهرس الأجزاء',
                          style: GoogleFonts.cairo(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textFor(mode),
                          ),
                        ),
                        Text(
                          '٣٠ جزءاً • انتقل مباشرة لبداية أي جزء',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppTheme.mutedTextFor(mode),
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
                      'الحالي: ج ${toArabicDigits(currentJuz)}',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                itemCount: kJuzs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, index) {
                  final juz = kJuzs[index];
                  final endPage = index < kJuzs.length - 1
                      ? kJuzs[index + 1].startPage - 1
                      : 604;
                  final totalPages = (endPage - juz.startPage + 1).clamp(1, 604);
                  int readInJuz = 0;
                  for (var p = juz.startPage; p <= endPage; p++) {
                    if (visitedPages.contains(p)) readInJuz++;
                  }
                  final progress = readInJuz / totalPages;
                  final startSurah = surahByNumber(juz.startSurah);
                  final isCurrent = currentJuz == juz.number;

                  return Material(
                    color: isCurrent
                        ? accent.withValues(alpha: isDark ? 0.16 : 0.08)
                        : (isDark
                            ? AppColors.nightCard
                            : AppTheme.surfaceFor(mode)),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => onOpenPage(juz.startPage),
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
                                : AppTheme.borderFor(mode),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                IslamicStarBadge(
                                  label: toArabicDigits(juz.number),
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
                                        juz.title,
                                        style: GoogleFonts.cairo(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: isCurrent
                                              ? accent
                                              : AppTheme.textFor(mode),
                                        ),
                                      ),
                                      Text(
                                        'يبدأ من سورة ${startSurah.name} • آية ${toArabicDigits(juz.startAyah)}',
                                        style: GoogleFonts.cairo(
                                          fontSize: 12,
                                          color: AppTheme.mutedTextFor(mode),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'ص ${toArabicDigits(juz.startPage)}',
                                      style: GoogleFonts.cairo(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: accent,
                                      ),
                                    ),
                                    Text(
                                      'إلى ${toArabicDigits(endPage)}',
                                      style: GoogleFonts.cairo(
                                        fontSize: 11,
                                        color: AppTheme.mutedTextFor(mode),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (readInJuz > 0) ...[
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 4,
                                  backgroundColor: AppTheme.borderFor(mode),
                                  valueColor: AlwaysStoppedAnimation(accent),
                                ),
                              ),
                            ],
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
