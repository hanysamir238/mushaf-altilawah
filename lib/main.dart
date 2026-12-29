import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'controllers/recitation_controller.dart';
import 'data/quran_data.dart';
import 'data/reciters_data.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/juz_index_screen.dart';
import 'screens/mushaf_reader_screen.dart';
import 'screens/surah_index_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.init();
  runApp(MushafAlTilawahApp(storage: storage));
}

class MushafAlTilawahApp extends StatefulWidget {
  final StorageService storage;
  const MushafAlTilawahApp({super.key, required this.storage});

  @override
  State<MushafAlTilawahApp> createState() => _MushafAlTilawahAppState();
}

class _MushafAlTilawahAppState extends State<MushafAlTilawahApp> {
  late ReadingMode _mode;
  late int _currentPage;
  late Set<int> _visitedPages;
  late List<BookmarkItem> _bookmarks;
  late RecitationController _recitation;

  int _tabIndex = 0; // 0: Mushaf, 1: Surahs, 2: Juzs, 3: Bookmarks
  bool _chromeVisible = true;
  final GlobalKey<MushafReaderScreenState> _readerKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _mode = widget.storage.getReadingMode();
    _currentPage = widget.storage.getLastPage();
    _visitedPages = widget.storage.getVisitedPages();
    _bookmarks = widget.storage.getBookmarks();
    _recitation = RecitationController(
      initialReciter: reciterById(widget.storage.getReciterId()),
    );
    _recitation.addListener(() {
      widget.storage.setReciterId(_recitation.reciter.id);
    });
  }

  void _onPageChanged(int page) {
    final safe = page.clamp(1, 604);
    if (_currentPage == safe && _visitedPages.contains(safe)) return;
    setState(() {
      _currentPage = safe;
      _visitedPages.add(safe);
    });
    widget.storage.setLastPage(safe);
  }

  void _openPageInReader(int page) {
    _onPageChanged(page);
    setState(() {
      _tabIndex = 0;
      _chromeVisible = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readerKey.currentState?.jumpToPage(page);
    });
  }

  void _toggleBookmark([int? targetPage]) {
    final p = targetPage ?? _currentPage;
    final exists = _bookmarks.any((b) => b.page == p);
    final updated = List<BookmarkItem>.from(_bookmarks);
    if (exists) {
      updated.removeWhere((b) => b.page == p);
    } else {
      final meta = pageMeta(p);
      updated.insert(
        0,
        BookmarkItem(
          page: p,
          label: 'الجزء ${toArabicDigits(meta.juz)} • صفحة ${toArabicDigits(p)}',
          timestamp: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    }
    setState(() => _bookmarks = updated);
    widget.storage.saveBookmarks(updated);

    final ctx = _readerKey.currentContext ?? context;
    ScaffoldMessenger.maybeOf(ctx)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1600),
          content: Text(
            exists
                ? 'تمت إزالة العلامة عن صفحة ${toArabicDigits(p)}'
                : 'تم حفظ صفحة ${toArabicDigits(p)} في المفضلة',
            style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
          ),
        ),
      );
  }

  void _setMode(ReadingMode mode) {
    setState(() => _mode = mode);
    widget.storage.setReadingMode(mode);
  }

  @override
  void dispose() {
    _recitation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.buildTheme(_mode);
    final isDark = _mode == ReadingMode.dark;
    final accent = isDark ? AppColors.gold : AppColors.tealPrimary;
    final isBookmarked = _bookmarks.any((b) => b.page == _currentPage);

    return MaterialApp(
      title: 'مصحف التلاوة',
      debugShowCheckedModeBanner: false,
      theme: theme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      builder: (context, child) {
        final content = Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
        // Frame neatly as a mobile phone preview on wide desktop web screens.
        return LayoutBuilder(
          builder: (context, constraints) {
            if (kIsWeb && constraints.maxWidth > 540) {
              return Container(
                color: isDark
                    ? const Color(0xFF0A1011)
                    : const Color(0xFFE9E2D3),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Container(
                  width: 430,
                  height: constraints.maxHeight - 28,
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundFor(_mode),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF2B3B3E)
                          : const Color(0xFFD5CBB5),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.55 : 0.16,
                        ),
                        blurRadius: 34,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: content,
                ),
              );
            }
            return content;
          },
        );
      },
      home: Scaffold(
        extendBody: _tabIndex == 0 && !_chromeVisible,
        body: IndexedStack(
          index: _tabIndex,
          children: [
            MushafReaderScreen(
              key: _readerKey,
              mode: _mode,
              currentPage: _currentPage,
              isBookmarked: isBookmarked,
              recitation: _recitation,
              chromeVisible: _chromeVisible,
              onPageChanged: _onPageChanged,
              onToggleBookmark: () => _toggleBookmark(_currentPage),
              onModeChanged: _setMode,
              onToggleChromeVisibility: () {
                setState(() => _chromeVisible = !_chromeVisible);
              },
            ),
            SurahIndexScreen(
              mode: _mode,
              currentPage: _currentPage,
              onOpenPage: _openPageInReader,
            ),
            JuzIndexScreen(
              mode: _mode,
              currentPage: _currentPage,
              visitedPages: _visitedPages,
              onOpenPage: _openPageInReader,
            ),
            BookmarksScreen(
              mode: _mode,
              currentPage: _currentPage,
              visitedPages: _visitedPages,
              bookmarks: _bookmarks,
              onOpenPage: _openPageInReader,
              onRemoveBookmark: _toggleBookmark,
              onBookmarkCurrent: () => _toggleBookmark(_currentPage),
              onModeChanged: _setMode,
            ),
          ],
        ),
        bottomNavigationBar: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: (_tabIndex == 0 && !_chromeVisible) ? 0 : 72,
          curve: Curves.easeOutCubic,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: AppTheme.surfaceFor(_mode),
            border: Border(
              top: BorderSide(color: AppTheme.borderFor(_mode), width: 0.9),
            ),
          ),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: SizedBox(
              height: 71,
              child: NavigationBar(
                selectedIndex: _tabIndex,
                backgroundColor: AppTheme.surfaceFor(_mode),
                surfaceTintColor: Colors.transparent,
                indicatorColor: accent.withValues(alpha: isDark ? 0.22 : 0.12),
                height: 70,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                onDestinationSelected: (index) {
                  setState(() {
                    _tabIndex = index;
                    if (index == 0) _chromeVisible = true;
                  });
                },
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book_rounded, color: accent),
                    label: 'المصحف',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.format_list_bulleted_rounded),
                    selectedIcon: Icon(Icons.format_list_bulleted_rounded, color: accent),
                    label: 'السور',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.grid_view_outlined),
                    selectedIcon: Icon(Icons.grid_view_rounded, color: accent),
                    label: 'الأجزاء',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.bookmark_border_rounded),
                    selectedIcon: Icon(Icons.bookmark_rounded, color: accent),
                    label: 'المفضلة',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
