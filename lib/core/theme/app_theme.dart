import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Dark Theme Palette
  static const Color darkBackgroundColor = Color(0xFF0F0F16);
  static const Color darkCardColor = Color(0xFF1B1B26);
  static const Color darkCardBorderColor = Color(0xFF2E2E42);

  // Light Theme Palette
  static const Color lightBackgroundColor = Color(0xFFF8FAFC);
  static const Color lightCardColor = Color(0xFFFFFFFF);
  static const Color lightCardBorderColor = Color(0xFFE2E8F0);

  // Common Accents
  static const Color goldAccent = Color(0xFFFFD700);
  static const Color darkGoldAccent = Color(0xFFD97706);
  static const Color amberAccent = Color(0xFFF59E0B);
  static const Color tealAccent = Color(0xFF10B981);
  static const Color redStopColor = Color(0xFFEF4444);
  static const Color purpleSectionColor = Color(0xFF8B5CF6);
  static const Color textPrimaryDark = Color(0xFFF9FAFB);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);

  static ThemeData get darkTheme {
    final baseTextTheme = ThemeData.dark().textTheme;
    final devanagariFont = GoogleFonts.notoSansDevanagariTextTheme(baseTextTheme);

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackgroundColor,
      primaryColor: goldAccent,
      colorScheme: const ColorScheme.dark(
        primary: goldAccent,
        secondary: amberAccent,
        surface: darkCardColor,
        error: redStopColor,
      ),
      cardTheme: CardThemeData(
        color: darkCardColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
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
        iconTheme: const IconThemeData(color: goldAccent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkCardColor,
        selectedColor: goldAccent.withValues(alpha: 0.2),
        secondarySelectedColor: goldAccent,
        labelStyle: const TextStyle(color: textPrimaryDark, fontSize: 12),
        secondaryLabelStyle: const TextStyle(color: goldAccent, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkCardBorderColor),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: goldAccent,
        inactiveTrackColor: darkCardBorderColor,
        thumbColor: goldAccent,
        valueIndicatorColor: amberAccent,
        valueIndicatorTextStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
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

  static ThemeData get lightTheme {
    final baseTextTheme = ThemeData.light().textTheme;
    final devanagariFont = GoogleFonts.notoSansDevanagariTextTheme(baseTextTheme);

    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackgroundColor,
      primaryColor: darkGoldAccent,
      colorScheme: const ColorScheme.light(
        primary: darkGoldAccent,
        secondary: amberAccent,
        surface: lightCardColor,
        error: redStopColor,
      ),
      cardTheme: CardThemeData(
        color: lightCardColor,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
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
        iconTheme: const IconThemeData(color: darkGoldAccent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: lightCardColor,
        selectedColor: darkGoldAccent.withValues(alpha: 0.2),
        secondarySelectedColor: darkGoldAccent,
        labelStyle: const TextStyle(color: textPrimaryLight, fontSize: 12),
        secondaryLabelStyle: const TextStyle(color: darkGoldAccent, fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: lightCardBorderColor),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: darkGoldAccent,
        inactiveTrackColor: lightCardBorderColor,
        thumbColor: darkGoldAccent,
        valueIndicatorColor: amberAccent,
        valueIndicatorTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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

  // Helper alias for card color depending on theme brightness
  static Color cardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkCardColor : lightCardColor;
  }

  static Color cardBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkCardBorderColor : lightCardBorderColor;
  }
}
