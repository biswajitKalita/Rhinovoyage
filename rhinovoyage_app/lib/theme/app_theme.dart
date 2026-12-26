import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // V3 · Pro Travel App Palette
  static const Color v3Black = Color(0xFF111111);
  static const Color v3White = Color(0xFFFFFFFF);
  static const Color v3Surface = Color(0xFFF3F3F3);
  static const Color v3Divider = Color(0xFFE5E5E5);
  static const Color v3TextSecondary = Color(0xFF6B6B6B);
  static const Color v3TextMuted = Color(0xFF9A9A9A);
  static const Color v3Green = Color(0xFF0A7A4B);
  static const Color v3SplashGreen = Color(0xFF17402E);
  static const Color v3MapTint = Color(0xFFE8EDE9);

  // Legacy aliases kept for backwards compatibility with older screens
  static const Color primaryGreen = v3SplashGreen;
  static const Color kitGreen = v3Green;
  static const Color secondaryGreen = v3SplashGreen;
  static const Color deepForest = Color(0xFF0D2B1E);
  static const Color forestTint = Color(0xFFE8EDE9);
  static const Color forestSelected = Color(0xFFEAF1E8);

  static const Color primaryOrange = v3Black;
  static const Color lightOrange = Color(0xFFF39C12);
  static const Color peachActive = v3Surface;

  static const Color cream = v3White;
  static const Color creamInput = v3Surface;
  static const Color backgroundColor = v3White;
  static const Color surfaceWhite = v3White;
  static const Color borderCream = v3Divider;

  static const Color goldAccent = Color(0xFFD4A017);
  static const Color goldText = Color(0xFF8C6511);

  static const Color textPrimary = v3Black;
  static const Color textDark = v3Black;
  static const Color textColor = v3Black;
  static const Color textSecondary = v3TextSecondary;
  static const Color textMuted = v3TextMuted;
  static const Color textGray = v3TextSecondary;

  static const Color pendingBg = Color(0xFFFFF2CF);
  static const Color pendingText = Color(0xFF805C10);

  static const Color errorBg = Color(0xFFFEECEB);
  static const Color errorText = Color(0xFFB42318);
  static const Color errorRed = Color(0xFFB91C1C);

  static const Color blueInfo = Color(0xFF1D4ED8);

  // V3 Typography helper (Inter)
  static TextStyle inter(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = v3Black,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // Legacy typography helpers mapped cleanly to Inter for visual unity
  static TextStyle playfair(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color color = v3Black,
    double height = 1.25,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static TextStyle nunito(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = v3TextSecondary,
    double height = 1.4,
    double? letterSpacing,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: v3White,
      primaryColor: v3Black,
      colorScheme: const ColorScheme.light(
        primary: v3Black,
        secondary: v3Green,
        surface: v3White,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: v3White,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: v3Black),
        titleTextStyle: GoogleFonts.inter(
          color: v3Black,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.inter(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: v3Black,
        ),
        bodyLarge: GoogleFonts.inter(fontSize: 16, color: v3Black),
        bodyMedium: GoogleFonts.inter(fontSize: 14, color: v3TextSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: v3Black,
          foregroundColor: v3White,
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
