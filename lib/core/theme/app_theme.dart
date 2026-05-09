import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

export 'app_colors.dart';

class AppTheme {
  // Keep legacy aliases so call-sites that reference AppTheme.gold still compile.
  static const Color gold      = AppColors.accent;
  static const Color maroon    = AppColors.maroon;
  static const Color warmWhite = AppColors.surfaceLight;

  // ---------------------------------------------------------------------------
  // LIGHT THEME
  // ---------------------------------------------------------------------------
  static ThemeData lightTheme({Color? seasonColor}) {
    const primary = AppColors.maroon;
    final accent  = seasonColor ?? AppColors.accent;

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primary,
      onPrimary: Colors.white,
      secondary: accent,
      onSecondary: Colors.white,
      tertiary: accent,
      onTertiary: Colors.white,
      error: const Color(0xFFB00020),
      onError: Colors.white,
      surface: AppColors.surfaceLight,
      onSurface: AppColors.textPrimaryLight,
      secondaryContainer: accent.withValues(alpha: 0.12),
      onSecondaryContainer: AppColors.textPrimaryLight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surfaceLight,
      textTheme: _buildTextTheme(base: ThemeData.light().textTheme),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        titleTextStyle: GoogleFonts.cormorantGaramond(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: 1.2,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        shadowColor: Colors.black26,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.cardLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusLg)),
        margin: const EdgeInsets.symmetric(vertical: 4),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusMd)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: AppColors.lg, vertical: 4),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardLight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppColors.lg,
          vertical: AppColors.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(
          color: Colors.grey.shade400, fontSize: 14),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusLg)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.dividerLight,
        thickness: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.accent.withValues(alpha: 0.10),
        selectedColor: AppColors.accent.withValues(alpha: 0.20),
        labelStyle: GoogleFonts.inter(
          color: AppColors.maroon,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusPill)),
        padding: const EdgeInsets.symmetric(
          horizontal: AppColors.sm, vertical: 2),
        side: BorderSide.none,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.cardLight,
        selectedItemColor: AppColors.maroon,
        unselectedItemColor: Colors.grey.shade400,
        selectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w700, fontSize: 11),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
        type: BottomNavigationBarType.fixed,
        elevation: 12,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DARK THEME
  // ---------------------------------------------------------------------------
  static ThemeData darkTheme({Color? seasonColor}) {
    final accent = seasonColor ?? AppColors.accent;

    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: accent,
      onPrimary: Colors.black,
      secondary: accent,
      onSecondary: Colors.black,
      tertiary: accent,
      onTertiary: Colors.black,
      error: AppColors.error,
      onError: Colors.black,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      secondaryContainer: accent.withValues(alpha: 0.18),
      onSecondaryContainer: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surface,
      textTheme: _buildTextTheme(base: ThemeData.dark().textTheme, dark: true),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: AppColors.surfaceElevated,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: GoogleFonts.cormorantGaramond(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          letterSpacing: 1.2,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actionsIconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusLg)),
        margin: const EdgeInsets.symmetric(vertical: 4),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusMd)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: AppColors.lg, vertical: 4),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppColors.lg,
          vertical: AppColors.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2A2030)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2A2030)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(
          color: AppColors.textTertiary, fontSize: 14),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.black,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusLg)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.accent.withValues(alpha: 0.12),
        selectedColor: AppColors.accent.withValues(alpha: 0.25),
        labelStyle: GoogleFonts.inter(
          color: AppColors.accent,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusPill)),
        padding: const EdgeInsets.symmetric(
          horizontal: AppColors.sm, vertical: 2),
        side: BorderSide.none,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceElevated,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textTertiary,
        selectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w700, fontSize: 11),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
        type: BottomNavigationBarType.fixed,
        elevation: 12,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TEXT THEMES
  // ---------------------------------------------------------------------------
  static TextTheme _buildTextTheme({
    required TextTheme base,
    bool dark = false,
  }) {
    final base1 = dark ? AppColors.textPrimary    : AppColors.textPrimaryLight;
    final sub   = dark ? AppColors.textSecondary  : AppColors.textSecondaryLight;

    return base.copyWith(
      // ── Display (chapter numbers, big hero numerals) ────────────────────────
      displayLarge: GoogleFonts.cormorantGaramond(
        fontSize: 48, fontWeight: FontWeight.w500, color: base1),
      displayMedium: GoogleFonts.cormorantGaramond(
        fontSize: 36, fontWeight: FontWeight.w500, color: base1),
      displaySmall: GoogleFonts.cormorantGaramond(
        fontSize: 28, fontWeight: FontWeight.w500, color: base1),

      // ── Headlines (screen titles, hymn titles) ──────────────────────────────
      headlineLarge: GoogleFonts.cormorantGaramond(
        fontSize: 26, fontWeight: FontWeight.w600, color: base1,
        letterSpacing: 0.4),
      headlineMedium: GoogleFonts.cormorantGaramond(
        fontSize: 22, fontWeight: FontWeight.w600, color: base1,
        letterSpacing: 0.3),
      headlineSmall: GoogleFonts.cormorantGaramond(
        fontSize: 18, fontWeight: FontWeight.w600, color: base1,
        letterSpacing: 0.2),

      // ── Titles (section headers, list item titles) ──────────────────────────
      titleLarge: GoogleFonts.inter(
        fontSize: 17, fontWeight: FontWeight.w600, color: base1),
      titleMedium: GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w600, color: base1),
      titleSmall: GoogleFonts.inter(
        fontSize: 13, fontWeight: FontWeight.w600, color: base1),

      // ── Body (verse text handled separately via bibleTextStyle) ────────────
      bodyLarge: GoogleFonts.inter(
        fontSize: 17, fontWeight: FontWeight.w400, color: base1, height: 1.75),
      bodyMedium: GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w400, color: base1, height: 1.75),
      bodySmall: GoogleFonts.inter(
        fontSize: 13, fontWeight: FontWeight.w400, color: sub, height: 1.6),

      // ── Labels (caps tags like "UYU MUNSI", micro UI) ──────────────────────
      labelLarge: GoogleFonts.inter(
        fontSize: 13, fontWeight: FontWeight.w600, color: base1,
        letterSpacing: 1.0),
      labelMedium: GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w500, color: sub,
        letterSpacing: 0.8),
      labelSmall: GoogleFonts.inter(
        fontSize: 11, fontWeight: FontWeight.w500, color: sub,
        letterSpacing: 0.5),
    );
  }

  // ---------------------------------------------------------------------------
  // READING STYLES (used directly in Bible / Liturgy / Hymn readers)
  // ---------------------------------------------------------------------------
  static TextStyle bibleTextStyle({double fontSize = 18, bool dark = false}) {
    return GoogleFonts.notoSerif(
      fontSize: fontSize,
      height: 1.85,
      letterSpacing: 0.3,
      color: dark ? AppColors.textPrimary : AppColors.textPrimaryLight,
    );
  }

  static TextStyle liturgyTextStyle({
    double fontSize = 15,
    bool isCongregation = false,
    bool dark = false,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: isCongregation ? FontWeight.w600 : FontWeight.w400,
      height: 1.75,
      color: dark ? AppColors.textPrimary : AppColors.textPrimaryLight,
    );
  }

  static TextStyle hymnTextStyle({double fontSize = 16, bool dark = false}) {
    return GoogleFonts.notoSerif(
      fontSize: fontSize,
      height: 2.0,
      fontStyle: FontStyle.italic,
      color: dark ? AppColors.textPrimary : const Color(0xFF2A2A2A),
    );
  }

  // Uppercase section label — e.g. "UYU MUNSI", "BIBILIYA YERA"
  static TextStyle sectionLabel({bool dark = false}) {
    return GoogleFonts.inter(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.0,
      color: dark ? AppColors.textTertiary : AppColors.textTertiaryLight,
    );
  }

  // ---------------------------------------------------------------------------
  // GRADIENT HELPERS
  // ---------------------------------------------------------------------------
  static LinearGradient seasonGradient(Color seasonColor) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [seasonColor, Color.lerp(seasonColor, Colors.black, 0.3)!],
    );
  }

  static LinearGradient cardAccentGradient(Color color) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        color.withValues(alpha: 0.18),
        color.withValues(alpha: 0.05),
      ],
    );
  }

  static const LinearGradient goldGradient    = AppColors.goldGradient;
  static const LinearGradient maroonGradient  = AppColors.maroonGradient;
  static const LinearGradient liturgyGradient = AppColors.liturgyGradient;

  // ---------------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------------
  static Color liturgicalColorToColor(String? c, {bool useTint = false}) {
    Color base;
    switch (c) {
      case 'white':  base = const Color(0xFFF5F0DC);
      case 'green':  base = const Color(0xFF2E7D32);
      case 'purple': base = const Color(0xFF6A0DAD);
      case 'red':    base = const Color(0xFFD32F2F);
      case 'black':  base = const Color(0xFF37474F);
      default:       base = const Color(0xFF2E7D32);
    }
    return useTint ? base.withValues(alpha: 0.12) : base;
  }
}
