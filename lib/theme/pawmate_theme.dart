import 'package:material_ui/material_ui.dart';

/// PawMate sky-blue design tokens (see docs/EXPANSION_PLAN.md §4).
abstract final class PawMateColors {
  static const canvasBg = Color(0xFFF5FAFF);
  static const cardSurface = Colors.white;
  static const cardBorder = Color(0xFFE2EEF8);
  static const skySoft = Color(0xFFE6F3FC);
  static const brandSky = Color(0xFF2CB1F5);
  static const oceanPrimary = Color(0xFF006599);
  static const navyInk = Color(0xFF102A43);
  static const slateMuted = Color(0xFF52667A);
  static const sunshineBg = Color(0xFFFDE8A6);
  static const sunshineInk = Color(0xFF6E4B00);
  static const iceMintBg = Color(0xFFDFF1FD);
  static const iceMintInk = Color(0xFF005A8D);
  static const lavenderBg = Color(0xFFEEEAFE);
  static const lavenderInk = Color(0xFF3D2C8D);
  static const peachBg = Color(0xFFFFE5D0);
  static const peachInk = Color(0xFF8A420E);
  static const dangerCrimson = Color(0xFFB4232C);
  static const dangerSurface = Color(0xFFFDF2F2);
  static const emeraldBg = Color(0xFFD1FAE5);
  static const emeraldInk = Color(0xFF065F46);
}

abstract final class PawMateTheme {
  static const cardRadius = 24.0;
  static const buttonHeight = 52.0;

  static ThemeData light() {
    const c = PawMateColors.navyInk;
    final scheme = ColorScheme.fromSeed(
      seedColor: PawMateColors.brandSky,
      primary: PawMateColors.oceanPrimary,
      onPrimary: Colors.white,
      secondary: PawMateColors.brandSky,
      surface: PawMateColors.cardSurface,
      onSurface: c,
      error: PawMateColors.dangerCrimson,
    );
    final pill = RoundedRectangleBorder(borderRadius: BorderRadius.circular(999));
    const minSize = Size(64, buttonHeight);
    const label = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    final field = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: PawMateColors.cardBorder),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: PawMateColors.canvasBg,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(color: c, fontWeight: FontWeight.w800, letterSpacing: -.6),
        headlineSmall: TextStyle(color: c, fontWeight: FontWeight.w800, letterSpacing: -.4),
        titleLarge: TextStyle(color: c, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(color: c, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: c),
        bodyMedium: TextStyle(color: c),
        bodySmall: TextStyle(color: PawMateColors.slateMuted),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: PawMateColors.canvasBg,
        foregroundColor: c,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: PawMateColors.cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: PawMateColors.cardBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PawMateColors.oceanPrimary,
          foregroundColor: Colors.white,
          minimumSize: minSize,
          shape: pill,
          textStyle: label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PawMateColors.oceanPrimary,
          minimumSize: minSize,
          shape: pill,
          side: const BorderSide(color: PawMateColors.oceanPrimary, width: 1.5),
          textStyle: label,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: PawMateColors.oceanPrimary, textStyle: label),
      ),
      chipTheme: ChipThemeData(
        shape: pill,
        backgroundColor: Colors.white,
        selectedColor: PawMateColors.iceMintBg,
        side: const BorderSide(color: PawMateColors.cardBorder),
        labelStyle: const TextStyle(color: c, fontWeight: FontWeight.w600),
        checkmarkColor: PawMateColors.iceMintInk,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: field,
        enabledBorder: field,
      ),
      dividerTheme: const DividerThemeData(color: PawMateColors.cardBorder),
    );
  }
}
