import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/recitation_controller.dart';
import '../data/quran_data.dart';
import '../services/quran_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/reader_sheets.dart';
import '../widgets/web_mushaf_image.dart';

class MushafReaderScreen extends StatefulWidget {
  final ReadingMode mode;
  final int currentPage;
  final bool isBookmarked;
  final RecitationController recitation;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onToggleBookmark;
  final ValueChanged<ReadingMode> onModeChanged;
  final VoidCallback onToggleChromeVisibility;
  final bool chromeVisible;

  const MushafReaderScreen({
    super.key,
    required this.mode,
    required this.currentPage,
    required this.isBookmarked,
    required this.recitation,
    required this.onPageChanged,
    required this.onToggleBookmark,
    required this.onModeChanged,
    required this.onToggleChromeVisibility,
    required this.chromeVisible,
  });

  @override
  State<MushafReaderScreen> createState() => MushafReaderScreenState();
}

class MushafReaderScreenState extends State<MushafReaderScreen> {
  late PageController _pageController;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.currentPage - 1);
    widget.recitation.onPageComplete = (nextPage) {
      if (mounted && nextPage >= 1 && nextPage <= 604) {
        jumpToPage(nextPage);
      }
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.recitation.ensurePageLoaded(widget.currentPage, resetIndex: true);
    });
  }

  @override
  void didUpdateWidget(covariant MushafReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPage != widget.currentPage) {
      if (_pageController.hasClients) {
        final targetIndex = widget.currentPage - 1;
        if (_pageController.page?.round() != targetIndex) {
          _pageController.jumpToPage(targetIndex);
        }
      }
      widget.recitation.ensurePageLoaded(widget.currentPage, resetIndex: true);
    }
  }

  void jumpToPage(int page) {
    final safe = page.clamp(1, 604);
    widget.onPageChanged(safe);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        safe - 1,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _preloadNeighbors(int page) {
    if (kIsWeb) return;
    for (final neighbor in [page - 1, page + 1]) {
      if (neighbor >= 1 && neighbor <= 604) {
        final url = QuranApiService.pageImageUrl(neighbor);
        precacheImage(CachedNetworkImageProvider(url), context);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.mode == ReadingMode.dark;
    final accent = isDark ? AppColors.gold : AppColors.tealPrimary;
    final surface = AppTheme.surfaceFor(widget.mode);
    final meta = pageMeta(widget.currentPage);
    final surah = surahByNumber(meta.surah);

    return Scaffold(
      backgroundColor: AppTheme.backgroundFor(widget.mode),
      body: Stack(
        children: [
          // Main RTL PageView with authentic scanned Tajweed Mushaf pages
          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              physics: _isZoomed
                  ? const NeverScrollableScrollPhysics()
                  : const BouncingScrollPhysics(),
              itemCount: 604,
              onPageChanged: (index) {
                final newPage = index + 1;
                widget.onPageChanged(newPage);
                _preloadNeighbors(newPage);
              },
              itemBuilder: (context, index) {
                final pageNumber = index + 1;
                return _MushafPageTile(
                  pageNumber: pageNumber,
                  mode: widget.mode,
                  onTap: widget.onToggleChromeVisibility,
                  onZoomChanged: (zoomed) {
                    if (_isZoomed != zoomed) {
                      setState(() => _isZoomed = zoomed);
                    }
                  },
                );
              },
            ),
          ),

          // Subtle edge tap/chevron page turners on hover/visible chrome
          if (widget.chromeVisible) ...[
            Positioned(
              left: 6,
              top: MediaQuery.of(context).size.height * 0.44,
              child: _SidePageButton(
                icon: Icons.chevron_left_rounded,
                mode: widget.mode,
                enabled: widget.currentPage < 604,
                tooltip: 'الصفحة التالية',
                onPressed: () => jumpToPage(widget.currentPage + 1),
              ),
            ),
            Positioned(
              right: 6,
              top: MediaQuery.of(context).size.height * 0.44,
              child: _SidePageButton(
                icon: Icons.chevron_right_rounded,
                mode: widget.mode,
                enabled: widget.currentPage > 1,
                tooltip: 'الصفحة السابقة',
                onPressed: () => jumpToPage(widget.currentPage - 1),
              ),
            ),
          ],

          // Top Floating Header Bar
          AnimatedPositioned(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            top: widget.chromeVisible ? 0 : -110,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Container(
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: surface.withValues(alpha: isDark ? 0.94 : 0.96),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.borderFor(widget.mode)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Reading mode button
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'وضع القراءة',
                      onPressed: () => showReadingModeSheet(
                        context: context,
                        mode: widget.mode,
                        onChanged: widget.onModeChanged,
                      ),
                      icon: Icon(
                        widget.mode == ReadingMode.light
                            ? Icons.wb_sunny_outlined
                            : widget.mode == ReadingMode.sepia
                                ? Icons.auto_stories_outlined
                                : Icons.nights_stay_outlined,
                        size: 20,
                        color: AppTheme.textFor(widget.mode),
                      ),
                    ),

                    // Surah / Juz / Page Pill (tap for Quick Jump)
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => showJumpToPageSheet(
                          context: context,
                          mode: widget.mode,
                          currentPage: widget.currentPage,
                          onJump: jumpToPage,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'سورة ${surah.name}',
                                    style: GoogleFonts.amiri(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w700,
                                      height: 1.15,
                                      color: AppTheme.textFor(widget.mode),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 16,
                                    color: AppTheme.mutedTextFor(widget.mode),
                                  ),
                                ],
                              ),
                              Text(
                                'الجزء ${toArabicDigits(meta.juz)} • صفحة ${toArabicDigits(widget.currentPage)} من ٦٠٤',
                                style: GoogleFonts.cairo(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: accent,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Bookmark button
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: widget.isBookmarked
                          ? 'إزالة العلامة'
                          : 'حفظ علامة مرجعية',
                      onPressed: widget.onToggleBookmark,
                      icon: Icon(
                        widget.isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 22,
                        color: widget.isBookmarked
                            ? AppColors.gold
                            : AppTheme.textFor(widget.mode),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Floating Recitation Control Pill
          AnimatedPositioned(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            bottom: widget.chromeVisible ? 8 : -210,
            left: 10,
            right: 10,
            child: ListenableBuilder(
              listenable: widget.recitation,
              builder: (context, _) {
                final r = widget.recitation;
                final currentAyah = r.currentAyah;
                final isThisPage = r.loadedPage == widget.currentPage;
                final hasPending = r.hasPendingTap && r.pendingTapPage == widget.currentPage;
                final pendingAyah = (hasPending &&
                        r.pendingTapIndex != null &&
                        r.pendingTapIndex! < r.pageAyahs.length)
                    ? r.pageAyahs[r.pendingTapIndex!]
                    : null;

                return Container(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  decoration: BoxDecoration(
                    color: surface.withValues(alpha: isDark ? 0.96 : 0.98),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: (r.isPlaying || hasPending)
                          ? accent.withValues(alpha: 0.5)
                          : AppTheme.borderFor(widget.mode),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.12),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          // Reciter Chip (Tap to pick reciter)
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => showReciterPickerSheet(
                                context: context,
                                mode: widget.mode,
                                selected: r.reciter,
                                onSelected: r.setReciter,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.14),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.headphones_rounded,
                                      size: 18,
                                      color: accent,
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                r.reciter.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.cairo(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  height: 1.2,
                                                  color: AppTheme.textFor(widget.mode),
                                                ),
                                              ),
                                            ),
                                            Icon(
                                              Icons.arrow_drop_down_rounded,
                                              size: 18,
                                              color: AppTheme.mutedTextFor(widget.mode),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          r.error != null
                                              ? r.error!
                                              : hasPending && pendingAyah != null
                                                  ? 'آية ${toArabicDigits(pendingAyah.numberInSurah)} • ${toArabicDigits(r.pendingTapCount)}× — اضغط تاني لزيادة التكرار'
                                                  : r.memorizationMode
                                                      ? 'تكرار ${toArabicDigits(r.currentRepeat)} من ${toArabicDigits(r.repeatTarget)} • آية ${toArabicDigits(currentAyah?.numberInSurah ?? meta.ayah)}'
                                                      : isThisPage && currentAyah != null
                                                          ? 'آية ${toArabicDigits(currentAyah.numberInSurah)} • ${currentAyah.surahName}'
                                                          : 'اضغط على أي آية بعدد مرات التكرار',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.cairo(
                                            fontSize: 11,
                                            height: 1.2,
                                            fontWeight: (hasPending || r.memorizationMode)
                                                ? FontWeight.w700
                                                : FontWeight.w400,
                                            color: r.error != null
                                                ? const Color(0xFFB33939)
                                                : (hasPending || r.memorizationMode)
                                                    ? accent
                                                    : AppTheme.mutedTextFor(widget.mode),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(width: 4),

                          // Live +1 and cancel repeat buttons when repeating
                          if (r.memorizationMode && isThisPage) ...[
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: r.addOneMoreRepeat,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.gold.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.gold.withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Text(
                                  '+١',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? AppColors.goldLight : AppColors.tealDark,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: r.cancelMemorization,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFB33939).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 14,
                                  color: Color(0xFFB33939),
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                          ],

                          // Playback controls
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'الآية السابقة',
                            onPressed: () => r.previousAyah(widget.currentPage),
                            icon: Icon(
                              Icons.skip_next_rounded,
                              color: AppTheme.textFor(widget.mode),
                            ),
                          ),
                          Material(
                            color: accent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => r.togglePlayForPage(widget.currentPage),
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: r.isLoading
                                    ? Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: isDark
                                              ? AppColors.nightBg
                                              : Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        r.isPlaying && isThisPage
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        size: 22,
                                        color: isDark
                                            ? AppColors.nightBg
                                            : Colors.white,
                                      ),
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'الآية التالية',
                            onPressed: () => r.nextAyah(widget.currentPage),
                            icon: Icon(
                              Icons.skip_previous_rounded,
                              color: AppTheme.textFor(widget.mode),
                            ),
                          ),
                        ],
                      ),

                      // Interactive Multi-Tap Ayah Strip
                      if (isThisPage && r.pageAyahs.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: r.pageAyahs.length + 1,
                            separatorBuilder: (_, _) => const SizedBox(width: 6),
                            itemBuilder: (_, idx) {
                              if (idx == 0) {
                                return Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'اضغط بالعدد:',
                                      style: GoogleFonts.cairo(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              final ayahIdx = idx - 1;
                              final ayah = r.pageAyahs[ayahIdx];
                              final isPending = hasPending && r.pendingTapIndex == ayahIdx;
                              final isPlayingThis = isThisPage &&
                                  r.isPlaying &&
                                  r.currentIndex == ayahIdx;
                              final active = isPending || isPlayingThis;
                              final badgeCount = isPending
                                  ? r.pendingTapCount
                                  : (isPlayingThis && r.memorizationMode && r.isSingleAyahRepeat)
                                      ? r.repeatTarget
                                      : 0;

                              return GestureDetector(
                                onTap: () => r.registerAyahTap(
                                  page: widget.currentPage,
                                  ayahIndex: ayahIdx,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 140),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: badgeCount > 0 ? 10 : 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isPending
                                        ? AppColors.gold
                                        : isPlayingThis
                                            ? accent
                                            : (isDark
                                                ? AppColors.nightCard
                                                : AppColors.parchment),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: active
                                          ? Colors.transparent
                                          : AppTheme.borderFor(widget.mode),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        toArabicDigits(ayah.numberInSurah),
                                        style: GoogleFonts.cairo(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: isPending
                                              ? AppColors.nightBg
                                              : isPlayingThis
                                                  ? (isDark ? AppColors.nightBg : Colors.white)
                                                  : AppTheme.textFor(widget.mode),
                                        ),
                                      ),
                                      if (badgeCount > 0) ...[
                                        const SizedBox(width: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4.5,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isPending
                                                ? AppColors.nightBg.withValues(alpha: 0.2)
                                                : Colors.white.withValues(alpha: 0.25),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '×${toArabicDigits(badgeCount)}',
                                            style: GoogleFonts.cairo(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: isPending
                                                  ? AppColors.nightBg
                                                  : (isDark ? AppColors.nightBg : Colors.white),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],

                      const SizedBox(height: 6),
                      // Quick Action Strip: Tafsir / Tahfiz / Jump
                      Row(
                        children: [
                          Expanded(
                            child: _MiniPillAction(
                              icon: Icons.auto_awesome_outlined,
                              label: 'التفسير',
                              mode: widget.mode,
                              onTap: () => showTafsirSheet(
                                context: context,
                                mode: widget.mode,
                                page: widget.currentPage,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _MiniPillAction(
                              icon: Icons.repeat_rounded,
                              label: r.memorizationMode
                                  ? 'التكرار (${toArabicDigits(r.currentRepeat)}/${toArabicDigits(r.repeatTarget)})'
                                  : 'التحفيظ',
                              highlighted: r.memorizationMode,
                              mode: widget.mode,
                              onTap: () => showMemorizationSheet(
                                context: context,
                                mode: widget.mode,
                                page: widget.currentPage,
                                controller: r,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _MiniPillAction(
                              icon: Icons.touch_app_rounded,
                              label: 'آيات الصفحة',
                              mode: widget.mode,
                              onTap: () => showInteractiveAyahsSheet(
                                context: context,
                                mode: widget.mode,
                                page: widget.currentPage,
                                controller: r,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MushafPageTile extends StatefulWidget {
  final int pageNumber;
  final ReadingMode mode;
  final VoidCallback onTap;
  final ValueChanged<bool> onZoomChanged;

  const _MushafPageTile({
    required this.pageNumber,
    required this.mode,
    required this.onTap,
    required this.onZoomChanged,
  });

  @override
  State<_MushafPageTile> createState() => _MushafPageTileState();
}

class _MushafPageTileState extends State<_MushafPageTile> {
  final TransformationController _txController = TransformationController();
  int _retryCount = 0;

  @override
  void initState() {
    super.initState();
    _txController.addListener(_checkZoom);
  }

  void _checkZoom() {
    final scale = _txController.value.getMaxScaleOnAxis();
    widget.onZoomChanged(scale > 1.05);
  }

  void _handleDoubleTap() {
    final scale = _txController.value.getMaxScaleOnAxis();
    if (scale > 1.1) {
      _txController.value = Matrix4.identity();
    } else {
      _txController.value = Matrix4.identity()..scaleByDouble(1.85, 1.85, 1.0, 1.0);
    }
  }

  @override
  void dispose() {
    _txController.removeListener(_checkZoom);
    _txController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = QuranApiService.pageImageUrl(widget.pageNumber);
    final filter = AppTheme.pageFilterFor(widget.mode);
    final isDark = widget.mode == ReadingMode.dark;
    final accent = isDark ? AppColors.gold : AppColors.tealPrimary;

    Widget buildImage() {
      final urlWithRetry =
          _retryCount == 0 ? imageUrl : '$imageUrl?r=$_retryCount';

      Widget errorWidget() {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off_rounded, size: 42, color: accent),
                const SizedBox(height: 10),
                Text(
                  'تعذر تحميل الصفحة ${toArabicDigits(widget.pageNumber)}',
                  style: GoogleFonts.cairo(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: accent),
                  onPressed: () => setState(() => _retryCount++),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text('إعادة المحاولة', style: GoogleFonts.cairo()),
                ),
              ],
            ),
          ),
        );
      }

      Widget loadingWidget() {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: accent,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'صفحة ${toArabicDigits(widget.pageNumber)}',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: AppTheme.mutedTextFor(widget.mode),
                ),
              ),
            ],
          ),
        );
      }

      if (kIsWeb) {
        return buildWebMushafImage(
          imageUrl: urlWithRetry,
          mode: widget.mode,
          viewIdSuffix: widget.pageNumber,
        );
      }

      return CachedNetworkImage(
        imageUrl: urlWithRetry,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        placeholder: (_, _) => loadingWidget(),
        errorWidget: (_, _, _) => errorWidget(),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _txController,
        minScale: 1.0,
        maxScale: 3.5,
        panEnabled: true,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 58, 4, 150),
            child: AspectRatio(
              aspectRatio: 1358 / 1968,
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1D2424) : const Color(0xFFFFFDF7),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: isDark ? 0.25 : 0.35),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: (!kIsWeb && filter != null)
                    ? ColorFiltered(colorFilter: filter, child: buildImage())
                    : buildImage(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidePageButton extends StatelessWidget {
  final IconData icon;
  final ReadingMode mode;
  final bool enabled;
  final String tooltip;
  final VoidCallback onPressed;

  const _SidePageButton({
    required this.icon,
    required this.mode,
    required this.enabled,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    final isDark = mode == ReadingMode.dark;
    return Material(
      color: AppTheme.surfaceFor(mode).withValues(alpha: isDark ? 0.72 : 0.78),
      shape: const CircleBorder(),
      elevation: 1,
      child: IconButton(
        visualDensity: VisualDensity.compact,
        iconSize: 22,
        tooltip: tooltip,
        color: AppTheme.textFor(mode).withValues(alpha: 0.78),
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }
}

class _MiniPillAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final ReadingMode mode;
  final bool highlighted;
  final VoidCallback onTap;

  const _MiniPillAction({
    required this.icon,
    required this.label,
    required this.mode,
    this.highlighted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = mode == ReadingMode.dark;
    final accent = isDark ? AppColors.gold : AppColors.tealPrimary;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
        decoration: BoxDecoration(
          color: highlighted
              ? accent.withValues(alpha: 0.16)
              : (isDark ? AppColors.nightCard : AppColors.parchment),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: highlighted
                ? accent.withValues(alpha: 0.45)
                : AppTheme.borderFor(mode),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: highlighted ? accent : AppTheme.mutedTextFor(mode),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: highlighted ? accent : AppTheme.textFor(mode),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
