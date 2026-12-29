import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/recitation_controller.dart';
import '../data/quran_data.dart';
import '../data/reciters_data.dart';
import '../services/quran_api_service.dart';
import '../theme/app_theme.dart';
import 'ornaments.dart';

Future<void> showReciterPickerSheet({
  required BuildContext context,
  required ReadingMode mode,
  required ReciterInfo selected,
  required ValueChanged<ReciterInfo> onSelected,
}) {
  final isDark = mode == ReadingMode.dark;
  final accent = isDark ? AppColors.gold : AppColors.tealPrimary;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  children: [
                    Icon(Icons.record_voice_over_rounded, color: accent, size: 22),
                    const SizedBox(width: 10),
                    Text(
                      'اختر القارئ',
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const GoldDivider(horizontalPadding: 20),
              Flexible(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: kReciters.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (_, index) {
                    final reciter = kReciters[index];
                    final isActive = reciter.id == selected.id;
                    return Material(
                      color: isActive
                          ? accent.withValues(alpha: isDark ? 0.16 : 0.09)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isActive
                                ? accent.withValues(alpha: 0.45)
                                : Colors.transparent,
                          ),
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isActive
                                ? accent
                                : _borderForOrDefault(mode),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isActive
                                ? Icons.graphic_eq_rounded
                                : Icons.person_outline_rounded,
                            color: isActive
                                ? (isDark ? AppColors.nightBg : Colors.white)
                                : AppTheme.mutedTextFor(mode),
                            size: 20,
                          ),
                        ),
                        title: Text(
                          reciter.name,
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                            color: isActive ? accent : AppTheme.textFor(mode),
                          ),
                        ),
                        subtitle: Text(
                          reciter.subtitle,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppTheme.mutedTextFor(mode),
                          ),
                        ),
                        trailing: isActive
                            ? Icon(Icons.check_circle_rounded, color: accent)
                            : null,
                        onTap: () {
                          onSelected(reciter);
                          Navigator.pop(ctx);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Color _borderForOrDefault(ReadingMode mode) {
  return mode == ReadingMode.dark
      ? const Color(0xFF283A3D)
      : AppColors.parchmentDeep;
}

Future<void> showJumpToPageSheet({
  required BuildContext context,
  required ReadingMode mode,
  required int currentPage,
  required ValueChanged<int> onJump,
}) {
  final isDark = mode == ReadingMode.dark;
  final accent = isDark ? AppColors.gold : AppColors.tealPrimary;
  final controller = TextEditingController(text: currentPage.toString());
  double sliderValue = currentPage.toDouble();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final targetPage = sliderValue.round().clamp(1, 604);
          final meta = pageMeta(targetPage);
          final surah = surahByNumber(meta.surah);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              6,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'الانتقال السريع إلى صفحة',
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.14 : 0.07),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: accent.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      IslamicStarBadge(
                        label: toArabicDigits(targetPage),
                        size: 46,
                        color: accent,
                        textColor: accent,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'سورة ${surah.name}',
                              style: GoogleFonts.cairo(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'الجزء ${toArabicDigits(meta.juz)} • تبدأ من الآية ${toArabicDigits(meta.ayah)}',
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                color: AppTheme.mutedTextFor(mode),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Slider(
                  min: 1,
                  max: 604,
                  value: sliderValue,
                  onChanged: (v) {
                    setModalState(() {
                      sliderValue = v;
                      controller.text = v.round().toString();
                    });
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('١', style: GoogleFonts.cairo(fontSize: 12, color: AppTheme.mutedTextFor(mode))),
                    Text('٣٠١', style: GoogleFonts.cairo(fontSize: 12, color: AppTheme.mutedTextFor(mode))),
                    Text('٦٠٤', style: GoogleFonts.cairo(fontSize: 12, color: AppTheme.mutedTextFor(mode))),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          hintText: 'رقم الصفحة (1 - 604)',
                          filled: true,
                          fillColor: isDark ? AppColors.nightCard : AppColors.parchment,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: AppTheme.borderFor(mode)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: AppTheme.borderFor(mode)),
                          ),
                        ),
                        onChanged: (val) {
                          final parsed = int.tryParse(val);
                          if (parsed != null && parsed >= 1 && parsed <= 604) {
                            setModalState(() => sliderValue = parsed.toDouble());
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: isDark ? AppColors.nightBg : Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        final parsed = int.tryParse(controller.text.trim()) ?? targetPage;
                        onJump(parsed.clamp(1, 604));
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.menu_book_rounded, size: 18),
                      label: Text(
                        'انتقال',
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Future<void> showReadingModeSheet({
  required BuildContext context,
  required ReadingMode mode,
  required ValueChanged<ReadingMode> onChanged,
}) {
  final isDark = mode == ReadingMode.dark;
  final accent = isDark ? AppColors.gold : AppColors.tealPrimary;

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'وضع القراءة والمظهر',
                style: GoogleFonts.cairo(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                children: ReadingMode.values.map((m) {
                  final selected = m == mode;
                  final swatchBg = AppTheme.backgroundFor(m);
                  final swatchInk = AppTheme.textFor(m);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          onChanged(m);
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                          decoration: BoxDecoration(
                            color: swatchBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected ? accent : AppTheme.borderFor(mode),
                              width: selected ? 2.2 : 1,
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
                                color: selected ? accent : swatchInk,
                                size: 26,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                m.label,
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: swatchInk,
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
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showTafsirSheet({
  required BuildContext context,
  required ReadingMode mode,
  required int page,
}) {
  final isDark = mode == ReadingMode.dark;
  final accent = isDark ? AppColors.gold : AppColors.tealPrimary;
  final meta = pageMeta(page);
  final surah = surahByNumber(meta.surah);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return SafeArea(
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.78,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome_outlined, color: accent, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'التفسير الميسر',
                            style: GoogleFonts.cairo(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'سورة ${surah.name} • صفحة ${toArabicDigits(page)}',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              color: AppTheme.mutedTextFor(mode),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const GoldDivider(horizontalPadding: 20),
              Expanded(
                child: FutureBuilder<List<TafsirItem>>(
                  future: QuranApiService.fetchPageTafsir(page),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: accent),
                            const SizedBox(height: 12),
                            Text(
                              'جاري تحميل التفسير الميسر...',
                              style: GoogleFonts.cairo(
                                color: AppTheme.mutedTextFor(mode),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'تعذر تحميل التفسير حالياً. تأكد من الاتصال بالإنترنت وحاول مرة أخرى.',
                            style: GoogleFonts.cairo(
                              color: AppTheme.mutedTextFor(mode),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    final items = snapshot.data!;
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (_, index) {
                        final item = items[index];
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.nightCard : AppColors.parchment,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppTheme.borderFor(mode)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'الآية ${toArabicDigits(item.numberInSurah)}',
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    item.surahName,
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      color: AppTheme.mutedTextFor(mode),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                item.ayahText,
                                style: GoogleFonts.amiri(
                                  fontSize: 21,
                                  height: 1.9,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textFor(mode),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Divider(
                                height: 1,
                                color: AppTheme.borderFor(mode),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                item.tafsirText,
                                style: GoogleFonts.cairo(
                                  fontSize: 14,
                                  height: 1.75,
                                  color: AppTheme.mutedTextFor(mode),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showMemorizationSheet({
  required BuildContext context,
  required ReadingMode mode,
  required int page,
  required RecitationController controller,
}) async {
  final isDark = mode == ReadingMode.dark;
  final accent = isDark ? AppColors.gold : AppColors.tealPrimary;
  final ayahs = await controller.ensurePageLoaded(page, resetIndex: false);
  if (!context.mounted) return;
  if (ayahs.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تعذر تحميل آيات هذه الصفحة حالياً',
          style: GoogleFonts.cairo(),
        ),
      ),
    );
    return;
  }

  int startIdx = controller.rangeStart.clamp(0, ayahs.length - 1);
  int endIdx = controller.rangeEnd.clamp(startIdx, ayahs.length - 1);
  int repeatCount = controller.repeatTarget.clamp(1, 10);
  if (repeatCount == 1) repeatCount = 3;

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.repeat_rounded, color: accent, size: 22),
                      const SizedBox(width: 10),
                      Text(
                        'وضع التحفيظ والتكرار',
                        style: GoogleFonts.cairo(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'حدد نطاق الآيات وعدد مرات التكرار لهذه الصفحة (${toArabicDigits(page)})',
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      color: AppTheme.mutedTextFor(mode),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _DropdownBox(
                          label: 'من آية',
                          mode: mode,
                          value: startIdx,
                          items: List.generate(ayahs.length, (i) {
                            final a = ayahs[i];
                            return DropdownMenuItem(
                              value: i,
                              child: Text(
                                toArabicDigits(a.numberInSurah),
                                style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                              ),
                            );
                          }),
                          onChanged: (v) {
                            if (v == null) return;
                            setModalState(() {
                              startIdx = v;
                              if (endIdx < startIdx) endIdx = startIdx;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DropdownBox(
                          label: 'إلى آية',
                          mode: mode,
                          value: endIdx,
                          items: List.generate(ayahs.length - startIdx, (offset) {
                            final idx = startIdx + offset;
                            final a = ayahs[idx];
                            return DropdownMenuItem(
                              value: idx,
                              child: Text(
                                toArabicDigits(a.numberInSurah),
                                style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                              ),
                            );
                          }),
                          onChanged: (v) {
                            if (v == null) return;
                            setModalState(() => endIdx = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DropdownBox(
                          label: 'التكرار',
                          mode: mode,
                          value: repeatCount,
                          items: List.generate(10, (i) {
                            final count = i + 1;
                            return DropdownMenuItem(
                              value: count,
                              child: Text(
                                '${toArabicDigits(count)}×',
                                style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                              ),
                            );
                          }),
                          onChanged: (v) {
                            if (v == null) return;
                            setModalState(() => repeatCount = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: isDark ? AppColors.nightBg : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      controller.startMemorization(
                        page: page,
                        startIndex: startIdx,
                        endIndex: endIdx,
                        repeatCount: repeatCount,
                      );
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      'ابدأ التحفيظ والتكرار',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (controller.memorizationMode) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        controller.cancelMemorization();
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        'إيقاف وضع التكرار',
                        style: GoogleFonts.cairo(
                          color: const Color(0xFFB33939),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _DropdownBox extends StatelessWidget {
  final String label;
  final ReadingMode mode;
  final int value;
  final List<DropdownMenuItem<int>> items;
  final ValueChanged<int?> onChanged;

  const _DropdownBox({
    required this.label,
    required this.mode,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = mode == ReadingMode.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12,
            color: AppTheme.mutedTextFor(mode),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.nightCard : AppColors.parchment,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderFor(mode)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

/// Interactive bottom sheet showing all verses on the current page.
/// Tapping any verse card N times queues that exact repeat count (e.g., 3 taps = 3x).
Future<void> showInteractiveAyahsSheet({
  required BuildContext context,
  required ReadingMode mode,
  required int page,
  required RecitationController controller,
}) async {
  final isDark = mode == ReadingMode.dark;
  final accent = isDark ? AppColors.gold : AppColors.tealPrimary;
  final ayahs = await controller.ensurePageLoaded(page, resetIndex: false);
  if (!context.mounted) return;
  if (ayahs.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تعذر تحميل آيات هذه الصفحة حالياً',
          style: GoogleFonts.cairo(),
        ),
      ),
    );
    return;
  }

  final meta = pageMeta(page);
  final surah = surahByNumber(meta.surah);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return SafeArea(
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.78,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final hasPending = controller.hasPendingTap &&
                  controller.pendingTapPage == page;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                    child: Row(
                      children: [
                        Icon(Icons.touch_app_rounded, color: accent, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'التكرار التفاعلي باللمس',
                                style: GoogleFonts.cairo(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'سورة ${surah.name} • اضغط على الآية ٣ دوسات لتتكرر ٣ مرات بصوت ${controller.reciter.name}',
                                style: GoogleFonts.cairo(
                                  fontSize: 11.5,
                                  color: AppTheme.mutedTextFor(mode),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const GoldDivider(horizontalPadding: 20),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                      itemCount: ayahs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final ayah = ayahs[index];
                        final isPending = hasPending &&
                            controller.pendingTapIndex == index;
                        final isPlayingThis = controller.loadedPage == page &&
                            controller.isPlaying &&
                            controller.currentIndex == index;
                        final active = isPending || isPlayingThis;

                        return Material(
                          color: isPending
                              ? AppColors.gold.withValues(alpha: isDark ? 0.22 : 0.16)
                              : isPlayingThis
                                  ? accent.withValues(alpha: isDark ? 0.18 : 0.09)
                                  : (isDark
                                      ? AppColors.nightCard
                                      : AppColors.parchment),
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => controller.registerAyahTap(
                              page: page,
                              ayahIndex: index,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isPending
                                      ? AppColors.gold
                                      : isPlayingThis
                                          ? accent
                                          : AppTheme.borderFor(mode),
                                  width: active ? 1.6 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      IslamicStarBadge(
                                        label: toArabicDigits(ayah.numberInSurah),
                                        size: 34,
                                        color: isPending ? AppColors.gold : accent,
                                        textColor: isPending ? AppColors.gold : accent,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          isPending
                                              ? 'تم الضغط ${toArabicDigits(controller.pendingTapCount)}× — جاري تجهيز التكرار'
                                              : isPlayingThis && controller.memorizationMode
                                                  ? 'يعمل الآن • تكرار ${toArabicDigits(controller.currentRepeat)} من ${toArabicDigits(controller.repeatTarget)}'
                                                  : isPlayingThis
                                                      ? 'يعمل الآن بصوت ${controller.reciter.name}'
                                                      : 'اضغط بعدد مرات التكرار المطلوبة',
                                          style: GoogleFonts.cairo(
                                            fontSize: 11.5,
                                            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                            color: isPending
                                                ? AppColors.gold
                                                : isPlayingThis
                                                    ? accent
                                                    : AppTheme.mutedTextFor(mode),
                                          ),
                                        ),
                                      ),
                                      if (isPending)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.gold,
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            '×${toArabicDigits(controller.pendingTapCount)}',
                                            style: GoogleFonts.cairo(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.nightBg,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    ayah.text,
                                    style: GoogleFonts.amiri(
                                      fontSize: 20,
                                      height: 1.85,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textFor(mode),
                                    ),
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
              );
            },
          ),
        ),
      );
    },
  );
}

