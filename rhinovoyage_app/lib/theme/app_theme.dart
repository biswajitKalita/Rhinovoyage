import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Figma UI Kit & Screen Palette (Assam Heritage & Forest Emerald)
  static const Color primaryGreen = Color(0xFF1B4332);
  static const Color kitGreen = Color(0xFF14532D);
  static const Color secondaryGreen = Color(0xFF1B4332);
  static const Color deepForest = Color(0xFF0D2B1E);
  static const Color forestTint = Color(0xFFECF3ED);
  static const Color forestSelected = Color(0xFFEAF1E8);

  static const Color primaryOrange = Color(0xFFE8651A);
  static const Color lightOrange = Color(0xFFF39C12);
  static const Color peachActive = Color(0xFFFDF0E8);

  static const Color cream = Color(0xFFFBF7F0);
  static const Color creamInput = Color(0xFFFAF8F3);
  static const Color backgroundColor = Color(0xFFFBF7F0);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color borderCream = Color(0xFFF0E8D8);

  static const Color goldAccent = Color(0xFFD4A017);
  static const Color goldText = Color(0xFF8C6511);

  static const Color textPrimary = Color(0xFF1A1209);
  static const Color textDark = Color(0xFF1F2937);
  static const Color textColor = Color(0xFF1A1209);
  static const Color textSecondary = Color(0xFF4A3728);
  static const Color textMuted = Color(0xFF7A604F);
  static const Color textGray = Color(0xFF6B7280);

  static const Color pendingBg = Color(0xFFFFF2CF);
  static const Color pendingText = Color(0xFF805C10);

  static const Color errorBg = Color(0xFFFEECEB);
  static const Color errorText = Color(0xFFB42318);
  static const Color errorRed = Color(0xFFB91C1C);

  static const Color blueInfo = Color(0xFF1D4ED8);

  // Typography helpers
  static TextStyle playfair(
    double size, {
    FontWeight weight = FontWeight.w600,
    Color color = textPrimary,
    double height = 1.3,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static TextStyle nunito(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = textSecondary,
    double height = 1.4,
    double? letterSpacing,
  }) {
    return GoogleFonts.nunito(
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
      primaryColor: primaryGreen,
      scaffoldBackgroundColor: cream,
      appBarTheme: AppBarTheme(
        backgroundColor: cream,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: primaryGreen),
        titleTextStyle: GoogleFonts.playfairDisplay(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
      colorScheme: const ColorScheme.light(
        primary: primaryGreen,
        secondary: primaryOrange,
        surface: surfaceWhite,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: GoogleFonts.nunito(fontSize: 16, color: textPrimary),
        bodyMedium: GoogleFonts.nunito(fontSize: 14, color: textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryOrange,
          foregroundColor: textPrimary,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
