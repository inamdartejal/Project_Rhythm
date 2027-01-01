import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Megh Malhar" — Premium Indian Classical Music Streaming Theme
/// Midnight Blue Visual Identity
/// Emotional feeling: "Listening to Indian classical music under a quiet monsoon night sky."
class AppTheme {
  // ── Night Theme Tokens (Midnight Blue Identity) ──
  static const Color nightBgMain = Color(0xFF08101A);       // Midnight Background
  static const Color nightSurfaceNavy = Color(0xFF0F172A);   // Deep Navy
  static const Color nightSurfacePrimary = Color(0xFF122440);// Dark Blue Surface
  static const Color nightSurfaceRoyal = Color(0xFF1E3A8A);  // Royal Blue
  static const Color nightPrimaryAccent = Color(0xFF2563EB); // Primary Blue (CTA)
  static const Color nightElectricBlue = Color(0xFF388BFF);  // Electric Blue (Active controls/play)
  static const Color nightSoftSky = Color(0xFF93C5FD);       // Soft Sky Blue
  static const Color nightTextPrimary = Color(0xFFF5F7FA);   // Primary Text
  static const Color nightTextSecondary = Color(0xFFA8B4C5); // Secondary Text
  static const Color nightBorder = Color(0xFF263A52);        // Subtle Navy Border
  static const Color nightPlayerBg = Color(0xFF0F172A);      // Mini Player Dark Surface
  static const Color nightPlayerAccent = Color(0xFF388BFF);  // Electric Blue Scrubber & Toggle

  // ── Day Theme Tokens (Ivory & Sapphire) ──
  static const Color dayBgMain = Color(0xFFF5F7FA);          // Light Background
  static const Color daySurfacePrimary = Color(0xFFFFFFFF);   // White Surface
  static const Color daySurfaceSecondary = Color(0xFFEAF1F8); // Soft Blue-Gray Surface
  static const Color dayPrimaryAccent = Color(0xFF1D4ED8);    // Deep Sapphire Blue
  static const Color daySecondaryAccent = Color(0xFF2563EB);  // Primary Blue
  static const Color dayElectricBlue = Color(0xFF388BFF);     // Electric Blue
  static const Color dayTextPrimary = Color(0xFF172033);      // Dark Navy Text
  static const Color dayTextSecondary = Color(0xFF526174);    // Muted Slate Text
  static const Color dayBorder = Color(0xFFCBD5E1);           // Light Border
  static const Color dayPlayerBg = Color(0xFFFFFFFF);         // Light Mini Player Surface
  static const Color dayPlayerAccent = Color(0xFF388BFF);     // Electric Blue Accent

  // ── Functional Status Tokens ──
  static const Color statusSuccess = Color(0xFF10B981);
  static const Color statusError = Color(0xFFEF4444);

  // ── Backwards Compatibility Aliases ──
  static const Color pinkAccent = nightElectricBlue;
  static const Color deepPink = nightPrimaryAccent;
  static const Color orangeAccent = nightSoftSky;
  static const Color deepOrange = nightPrimaryAccent;
  static const Color goldAccent = nightSoftSky;
  static const Color amberAccent = nightSoftSky;
  static const Color tealAccent = nightElectricBlue;
  static const Color redStopColor = statusError;
  static const Color purpleSectionColor = nightPrimaryAccent;

  static const Color darkBackgroundColor = nightBgMain;
  static const Color darkCardColor = nightSurfacePrimary;
  static const Color darkCardBorderColor = nightBorder;

  static const Color lightBackgroundColor = dayBgMain;
  static const Color lightCardColor = daySurfacePrimary;
  static const Color lightCardBorderColor = dayBorder;

  static const Color textPrimaryDark = nightTextPrimary;
  static const Color textSecondaryDark = nightTextSecondary;
  static const Color textPrimaryLight = dayTextPrimary;
  static const Color textSecondaryLight = dayTextSecondary;

  // ── Monsoon & Night Sky Gradients ──
  static const LinearGradient nightGradient = LinearGradient(
    colors: [Color(0xFF0F172A), Color(0xFF08101A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient dayGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFEAF1F8)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF388BFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkHeroGradient = LinearGradient(
    colors: [Color(0xFF122440), Color(0xFF0F172A), Color(0xFF08101A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lightHeroGradient = LinearGradient(
    colors: [Color(0xFFEAF1F8), Color(0xFFFFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Night Theme (Midnight Blue Identity) ──
  static ThemeData get darkTheme {
    final baseTextTheme = ThemeData.dark().textTheme;
    final sansFont = GoogleFonts.plusJakartaSansTextTheme(baseTextTheme);

    return ThemeData(
      brightness: Brightness.dark,
      splashFactory: InkRipple.splashFactory,
      scaffoldBackgroundColor: nightBgMain,
      primaryColor: nightPrimaryAccent,
      colorScheme: const ColorScheme.dark(
        primary: nightPrimaryAccent,
        secondary: nightElectricBlue,
        surface: nightSurfacePrimary,
        error: statusError,
        onPrimary: Colors.white,
        onSurface: nightTextPrimary,
      ),
      cardTheme: CardThemeData(
        color: nightSurfacePrimary,
        elevation: 4,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: nightBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: nightSurfaceNavy,
        elevation: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: nightBorder, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: nightBgMain,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.cormorantGaramond(
          color: nightTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: nightElectricBlue),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: nightSurfaceNavy,
        selectedItemColor: nightElectricBlue,
        unselectedItemColor: nightTextSecondary,
        elevation: 12,
        type: BottomNavigationBarType.fixed,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: nightSurfaceNavy,
        selectedColor: nightSurfaceRoyal,
        secondarySelectedColor: nightPrimaryAccent,
        labelStyle: GoogleFonts.plusJakartaSans(color: nightTextPrimary, fontSize: 12, fontWeight: FontWeight.bold),
        secondaryLabelStyle: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: nightBorder, width: 1),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: nightElectricBlue,
        inactiveTrackColor: nightBorder,
        thumbColor: nightElectricBlue,
        overlayColor: Color(0x29388BFF),
        valueIndicatorColor: nightElectricBlue,
        valueIndicatorTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        trackHeight: 4,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: nightPrimaryAccent,
        foregroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: nightPrimaryAccent,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: nightElectricBlue,
          side: const BorderSide(color: nightElectricBlue, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: nightBorder,
        thickness: 1,
        space: 1,
      ),
      textTheme: sansFont.copyWith(
        displayLarge: GoogleFonts.cormorantGaramond(color: nightTextPrimary, fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.cormorantGaramond(color: nightTextPrimary, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.cormorantGaramond(color: nightTextPrimary, fontWeight: FontWeight.bold),
        titleMedium: GoogleFonts.plusJakartaSans(color: nightTextPrimary, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.plusJakartaSans(color: nightTextPrimary),
        bodyMedium: GoogleFonts.plusJakartaSans(color: nightTextSecondary),
      ),
    );
  }

  // ── Day Theme (Ivory & Sapphire) ──
  static ThemeData get lightTheme {
    final baseTextTheme = ThemeData.light().textTheme;
    final sansFont = GoogleFonts.plusJakartaSansTextTheme(baseTextTheme);

    return ThemeData(
      brightness: Brightness.light,
      splashFactory: InkRipple.splashFactory,
      scaffoldBackgroundColor: dayBgMain,
      primaryColor: dayPrimaryAccent,
      colorScheme: const ColorScheme.light(
        primary: dayPrimaryAccent,
        secondary: dayElectricBlue,
        surface: daySurfacePrimary,
        error: statusError,
        onPrimary: Colors.white,
        onSurface: dayTextPrimary,
      ),
      cardTheme: CardThemeData(
        color: daySurfacePrimary,
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: dayBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: daySurfaceSecondary,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: dayBorder, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: dayBgMain,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.cormorantGaramond(
          color: dayTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: dayPrimaryAccent),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: daySurfacePrimary,
        selectedItemColor: dayElectricBlue,
        unselectedItemColor: dayTextSecondary,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: daySurfaceSecondary,
        selectedColor: dayPrimaryAccent,
        secondarySelectedColor: daySecondaryAccent,
        labelStyle: GoogleFonts.plusJakartaSans(color: dayTextPrimary, fontSize: 12, fontWeight: FontWeight.bold),
        secondaryLabelStyle: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: dayBorder, width: 1),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: dayElectricBlue,
        inactiveTrackColor: dayBorder,
        thumbColor: dayElectricBlue,
        overlayColor: Color(0x29388BFF),
        valueIndicatorColor: dayElectricBlue,
        valueIndicatorTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        trackHeight: 4,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: dayPrimaryAccent,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: dayPrimaryAccent,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: dayPrimaryAccent,
          side: const BorderSide(color: dayPrimaryAccent, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: dayBorder,
        thickness: 1,
        space: 1,
      ),
      textTheme: sansFont.copyWith(
        displayLarge: GoogleFonts.cormorantGaramond(color: dayTextPrimary, fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.cormorantGaramond(color: dayTextPrimary, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.cormorantGaramond(color: dayTextPrimary, fontWeight: FontWeight.bold),
        titleMedium: GoogleFonts.plusJakartaSans(color: dayTextPrimary, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.plusJakartaSans(color: dayTextPrimary),
        bodyMedium: GoogleFonts.plusJakartaSans(color: dayTextSecondary),
      ),
    );
  }

  // ── Context Helpers ──
  static Color cardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? nightSurfacePrimary : daySurfacePrimary;
  }

  static Color cardBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? nightBorder : dayBorder;
  }

  static Color accentColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? nightPrimaryAccent : dayPrimaryAccent;
  }

  static Color secondaryAccent(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? nightElectricBlue : dayElectricBlue;
  }

  static Color playerBg(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? nightPlayerBg : dayPlayerBg;
  }

  static Color playerAccent(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? nightPlayerAccent : dayPlayerAccent;
  }

  static Color playerTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? nightTextPrimary : dayTextPrimary;
  }
}
