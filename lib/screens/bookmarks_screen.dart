import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/quran_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornaments.dart';

class BookmarksScreen extends StatelessWidget {
  final ReadingMode mode;
  final int currentPage;
  final Set<int> visitedPages;
  final List<BookmarkItem> bookmarks;
  final ValueChanged<int> onOpenPage;
  final ValueChanged<int> onRemoveBookmark;
  final VoidCallback onBookmarkCurrent;
  final ValueChanged<ReadingMode> onModeChanged;

  const BookmarksScreen({
    super.key,
    required this.mode,
    required this.currentPage,
    required this.visitedPages,
    required this.bookmarks,
    required this.onOpenPage,
    required this.onRemoveBookmark,
    required this.onBookmarkCurrent,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = mode == ReadingMode.dark;
    final accent = isDark ? AppColors.gold : AppColors.tealPrimary;
    final meta = pageMeta(currentPage);
    final surah = surahByNumber(meta.surah);
    final progress = (visitedPages.length / 604).clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final isCurrentSaved = bookmarks.any((b) => b.page == currentPage);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 110),
          children: [
            Text(
              'المفضلة والختمة',
              style: GoogleFonts.cairo(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textFor(mode),
              ),
            ),
            Text(
              'تابع وردك اليومي وعلامات الوقف المحفوظة',
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: AppTheme.mutedTextFor(mode),
              ),
            ),
            const SizedBox(height: 16),

            // Khatmah Hero Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.nightCard : AppColors.tealPrimary,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDark
                      ? AppColors.gold.withValues(alpha: 0.35)
                      : AppColors.tealDark,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.tealDark.withValues(alpha: isDark ? 0.3 : 0.16),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 68,
                        height: 68,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 6,
                              backgroundColor: Colors.white.withValues(alpha: 0.18),
                              valueColor: const AlwaysStoppedAnimation(
                                AppColors.goldLight,
                              ),
                            ),
                            Text(
                              '${toArabicDigits(percent)}٪',
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'آخر موضع قراءة',
                              style: GoogleFonts.cairo(
                                color: AppColors.goldLight,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'سورة ${surah.name}',
                              style: GoogleFonts.amiri(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                              ),
                            ),
                            Text(
                              'صفحة ${toArabicDigits(currentPage)} • الجزء ${toArabicDigits(meta.juz)} • زرت ${toArabicDigits(visitedPages.length)} صفحة',
                              style: GoogleFonts.cairo(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: AppColors.nightBg,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => onOpenPage(currentPage),
                          icon: const Icon(Icons.menu_book_rounded, size: 18),
                          label: Text(
                            'متابعة التلاوة',
                            style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filledTonal(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          foregroundColor: isCurrentSaved
                              ? AppColors.goldLight
                              : Colors.white,
                          padding: const EdgeInsets.all(11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        tooltip: isCurrentSaved
                            ? 'الصفحة محفوظة'
                            : 'حفظ الصفحة الحالية',
                        onPressed: onBookmarkCurrent,
                        icon: Icon(
                          isCurrentSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_add_outlined,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Quick Reading Theme Selector
            Text(
              'وضع القراءة المفضل',
              style: GoogleFonts.cairo(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textFor(mode),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: ReadingMode.values.map((m) {
                final selected = m == mode;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: m == ReadingMode.dark ? 0 : 8,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => onModeChanged(m),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.backgroundFor(m),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? accent : AppTheme.borderFor(mode),
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              m == ReadingMode.light
                                  ? Icons.wb_sunny_outlined
                                  : m == ReadingMode.sepia
                                      ? Icons.auto_stories_outlined
                                      : Icons.nights_stay_outlined,
                              color: selected ? accent : AppTheme.textFor(m),
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              m.label,
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textFor(m),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'العلامات المرجعية',
                  style: GoogleFonts.cairo(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textFor(mode),
                  ),
                ),
                Text(
                  '${toArabicDigits(bookmarks.length)} علامة',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: AppTheme.mutedTextFor(mode),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (bookmarks.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.nightCard
                      : AppTheme.surfaceFor(mode),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.borderFor(mode)),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.bookmark_border_rounded,
                      size: 40,
                      color: AppColors.gold.withValues(alpha: 0.75),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'لا توجد علامات محفوظة بعد',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'اضغط على أيقونة العلامة أثناء القراءة لحفظ صفحتك والرجوع إليها سريعاً',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: AppTheme.mutedTextFor(mode),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...bookmarks.map((item) {
                final bMeta = pageMeta(item.page);
                final bSurah = surahByNumber(bMeta.surah);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: isDark
                        ? AppColors.nightCard
                        : AppTheme.surfaceFor(mode),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => onOpenPage(item.page),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.borderFor(mode)),
                        ),
                        child: Row(
                          children: [
                            IslamicStarBadge(
                              label: toArabicDigits(item.page),
                              size: 42,
                              color: AppColors.gold,
                              textColor: AppColors.gold,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'سورة ${bSurah.name}',
                                    style: GoogleFonts.amiri(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w700,
                                      height: 1.15,
                                    ),
                                  ),
                                  Text(
                                    item.label.isNotEmpty
                                        ? item.label
                                        : 'الجزء ${toArabicDigits(bMeta.juz)} • صفحة ${toArabicDigits(item.page)}',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      color: AppTheme.mutedTextFor(mode),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => onRemoveBookmark(item.page),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: AppTheme.mutedTextFor(mode),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
