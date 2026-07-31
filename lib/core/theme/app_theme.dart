import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── New Pink / Orange Palette ──

  // Primary Accents
  static const Color pinkAccent = Color(0xFFE91E63);
  static const Color deepPink = Color(0xFFC2185B);
  static const Color orangeAccent = Color(0xFFFF7043);
  static const Color deepOrange = Color(0xFFE64A19);
  static const Color goldAccent = Color(0xFFFFB74D);
  static const Color amberAccent = Color(0xFFFFC107);

  // Functional Colors
  static const Color tealAccent = Color(0xFF10B981);
  static const Color redStopColor = Color(0xFFEF4444);
  static const Color purpleSectionColor = Color(0xFF8B5CF6);

  // Dark Theme Palette
  static const Color darkBackgroundColor = Color(0xFF1A1A2E);
  static const Color darkCardColor = Color(0xFF262640);
  static const Color darkCardBorderColor = Color(0xFF3D3D5C);

  // Light Theme Palette
  static const Color lightBackgroundColor = Color(0xFFFFF5F5);
  static const Color lightCardColor = Color(0xFFFFFFFF);
  static const Color lightCardBorderColor = Color(0xFFFFCDD2);

  // Text Colors
  static const Color textPrimaryDark = Color(0xFFF9FAFB);
  static const Color textSecondaryDark = Color(0xFFB0A8C0);
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF6B5B7B);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [pinkAccent, orangeAccent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkHeroGradient = LinearGradient(
    colors: [Color(0xFF2D1B4E), Color(0xFF4A1942), Color(0xFF6B2D3E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lightHeroGradient = LinearGradient(
    colors: [Color(0xFFFFE0E6), Color(0xFFFFCCBC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Dark Theme ──
  static ThemeData get darkTheme {
    final baseTextTheme = ThemeData.dark().textTheme;
    final devanagariFont = GoogleFonts.notoSansDevanagariTextTheme(baseTextTheme);

    return ThemeData(
      brightness: Brightness.dark,
      splashFactory: InkRipple.splashFactory,
      scaffoldBackgroundColor: darkBackgroundColor,
      primaryColor: pinkAccent,
      colorScheme: const ColorScheme.dark(
        primary: pinkAccent,
        secondary: orangeAccent,
        surface: darkCardColor,
        error: redStopColor,
      ),
      cardTheme: CardThemeData(
        color: darkCardColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: darkCardBorderColor, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkBackgroundColor,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          color: textPrimaryDark,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: pinkAccent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkCardColor,
        selectedColor: pinkAccent.withValues(alpha: 0.25),
        secondarySelectedColor: pinkAccent,
        labelStyle: const TextStyle(color: textPrimaryDark, fontSize: 12),
        secondaryLabelStyle: const TextStyle(color: pinkAccent, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkCardBorderColor),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: pinkAccent,
        inactiveTrackColor: darkCardBorderColor,
        thumbColor: orangeAccent,
        valueIndicatorColor: deepPink,
        valueIndicatorTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: pinkAccent,
        foregroundColor: Colors.white,
      ),
      textTheme: devanagariFont.copyWith(
        displayLarge: GoogleFonts.outfit(color: textPrimaryDark, fontWeight: FontWeight.w800),
        displayMedium: GoogleFonts.outfit(color: textPrimaryDark, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.notoSansDevanagari(color: textPrimaryDark, fontWeight: FontWeight.bold),
        titleMedium: GoogleFonts.notoSansDevanagari(color: textPrimaryDark, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.notoSansDevanagari(color: textPrimaryDark),
        bodyMedium: GoogleFonts.notoSansDevanagari(color: textSecondaryDark),
      ),
    );
  }

  // ── Light Theme ──
  static ThemeData get lightTheme {
    final baseTextTheme = ThemeData.light().textTheme;
    final devanagariFont = GoogleFonts.notoSansDevanagariTextTheme(baseTextTheme);

    return ThemeData(
      brightness: Brightness.light,
      splashFactory: InkRipple.splashFactory,
      scaffoldBackgroundColor: lightBackgroundColor,
      primaryColor: deepPink,
      colorScheme: const ColorScheme.light(
        primary: deepPink,
        secondary: orangeAccent,
        surface: lightCardColor,
        error: redStopColor,
      ),
      cardTheme: CardThemeData(
        color: lightCardColor,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: lightCardBorderColor, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: lightBackgroundColor,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          color: textPrimaryLight,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: deepPink),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: lightCardColor,
        selectedColor: deepPink.withValues(alpha: 0.15),
        secondarySelectedColor: deepPink,
        labelStyle: const TextStyle(color: textPrimaryLight, fontSize: 12),
        secondaryLabelStyle: const TextStyle(color: deepPink, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: lightCardBorderColor),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: deepPink,
        inactiveTrackColor: lightCardBorderColor,
        thumbColor: orangeAccent,
        valueIndicatorColor: deepPink,
        valueIndicatorTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: deepPink,
        foregroundColor: Colors.white,
      ),
      textTheme: devanagariFont.copyWith(
        displayLarge: GoogleFonts.outfit(color: textPrimaryLight, fontWeight: FontWeight.w800),
        displayMedium: GoogleFonts.outfit(color: textPrimaryLight, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.notoSansDevanagari(color: textPrimaryLight, fontWeight: FontWeight.bold),
        titleMedium: GoogleFonts.notoSansDevanagari(color: textPrimaryLight, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.notoSansDevanagari(color: textPrimaryLight),
        bodyMedium: GoogleFonts.notoSansDevanagari(color: textSecondaryLight),
      ),
    );
  }

  // ── Helpers ──
  static Color cardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkCardColor : lightCardColor;
  }

  static Color cardBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkCardBorderColor : lightCardBorderColor;
  }

  static Color accentColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? pinkAccent : deepPink;
  }

  static Color secondaryAccent(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? orangeAccent : deepOrange;
  }
}
