import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

enum ReadingMode {
  light('نهاري', 'خلفية عاجية مشرقة'),
  sepia('ورقي دافئ', 'مريح للقراءة الطويلة'),
  dark('ليلي هادئ', 'إضاءة خافتة للعين');

  final String label;
  final String subtitle;
  const ReadingMode(this.label, this.subtitle);

  ReadingMode get next {
    final values = ReadingMode.values;
    return values[(index + 1) % values.length];
  }
}

class AppColors {
  // Primary Emerald-Teal harmonized with the Tajweed Mushaf turquoise border
  static const Color tealPrimary = Color(0xFF0E5A5C);
  static const Color tealDark = Color(0xFF083E40);
  static const Color tealLight = Color(0xFF1A7A7D);
  static const Color tealSoft = Color(0xFFE3F0F0);

  // Antique burnished gold accent
  static const Color gold = Color(0xFFC59B4A);
  static const Color goldLight = Color(0xFFE7D3A3);
  static const Color goldSoft = Color(0xFFF6EFE0);

  // Parchment & Warm Surfaces
  static const Color parchment = Color(0xFFFBF6EC);
  static const Color parchmentDeep = Color(0xFFF3EAD8);
  static const Color surfaceIvory = Color(0xFFFFFDF8);

  // Sepia Mode
  static const Color sepiaBg = Color(0xFFEDE0C4);
  static const Color sepiaSurface = Color(0xFFF5ECD8);

  // Night Mode (Deep slate-emerald, never purple)
  static const Color nightBg = Color(0xFF0F1718);
  static const Color nightSurface = Color(0xFF172325);
  static const Color nightCard = Color(0xFF1E2D30);
  static const Color nightText = Color(0xFFEBE6D8);
  static const Color nightMuted = Color(0xFFA0ABA9);

  // Ink / Text
  static const Color ink = Color(0xFF1B2B2C);
  static const Color inkMuted = Color(0xFF5D6D6C);
  static const Color borderLight = Color(0xFFE3DAC7);
}

class AppTheme {
  static Color backgroundFor(ReadingMode mode) {
    switch (mode) {
      case ReadingMode.light:
        return AppColors.parchment;
      case ReadingMode.sepia:
        return AppColors.sepiaBg;
      case ReadingMode.dark:
        return AppColors.nightBg;
    }
  }

  static Color surfaceFor(ReadingMode mode) {
    switch (mode) {
      case ReadingMode.light:
        return AppColors.surfaceIvory;
      case ReadingMode.sepia:
        return AppColors.sepiaSurface;
      case ReadingMode.dark:
        return AppColors.nightSurface;
    }
  }

  static Color textFor(ReadingMode mode) {
    return mode == ReadingMode.dark ? AppColors.nightText : AppColors.ink;
  }

  static Color mutedTextFor(ReadingMode mode) {
    return mode == ReadingMode.dark ? AppColors.nightMuted : AppColors.inkMuted;
  }

  static Color borderFor(ReadingMode mode) {
    return mode == ReadingMode.dark
        ? const Color(0xFF283A3D)
        : AppColors.borderLight;
  }

  /// Gentle color filter applied to scanned Mushaf page images.
  static ColorFilter? pageFilterFor(ReadingMode mode) {
    switch (mode) {
      case ReadingMode.light:
        return null;
      case ReadingMode.sepia:
        return const ColorFilter.matrix(<double>[
          0.96, 0.04, 0.0, 0, -4,
          0.02, 0.92, 0.02, 0, -8,
          0.0, 0.02, 0.78, 0, -10,
          0, 0, 0, 1, 0,
        ]);
      case ReadingMode.dark:
        // Soft dimmed warm tint so Tajweed colors remain readable without harsh glare
        return const ColorFilter.matrix(<double>[
          -0.82, 0, 0, 0, 224,
          0, -0.82, 0, 0, 220,
          0, 0, -0.80, 0, 206,
          0, 0, 0, 1, 0,
        ]);
    }
  }

  static ThemeData buildTheme(ReadingMode mode) {
    final isDark = mode == ReadingMode.dark;
    final bg = backgroundFor(mode);
    final surface = surfaceFor(mode);
    final onSurface = textFor(mode);
    final baseText = isDark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: isDark ? AppColors.gold : AppColors.tealPrimary,
        onPrimary: isDark ? AppColors.nightBg : Colors.white,
        secondary: AppColors.gold,
        onSecondary: AppColors.ink,
        error: const Color(0xFFB33939),
        onError: Colors.white,
        surface: surface,
        onSurface: onSurface,
        surfaceContainerHighest: isDark
            ? AppColors.nightCard
            : AppColors.parchmentDeep,
      ),
      textTheme: GoogleFonts.cairoTextTheme(baseText).apply(
        bodyColor: onSurface,
        displayColor: onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.cairo(
          color: onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.nightCard : surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderFor(mode)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? AppColors.nightSurface : surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: isDark ? AppColors.gold : AppColors.tealPrimary,
        thumbColor: isDark ? AppColors.gold : AppColors.tealPrimary,
        inactiveTrackColor: borderFor(mode),
      ),
    );
  }
}
