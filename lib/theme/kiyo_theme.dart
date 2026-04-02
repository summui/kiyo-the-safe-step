import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Senior-Friendly Theme Configuration
/// Background: Dark Blue (#001F3F)
/// Primary: Safety Yellow (#FFDC00)
/// Min Font Size: 24.0
class KiyoTheme {
  static const Color darkBlue = Color(0xFF001F3F);
  static const Color safetyYellow = Color(0xFFFFDC00);
  static const Color white = Color(0xFFFFFFFF);
  static const Color softWhite = Color(0xFFF5F5F5);
  static const Color errorRed = Color(0xFFFF4136);
  static const Color successGreen = Color(0xFF2ECC40);

  static const double minFontSize = 24.0;

  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: safetyYellow,
      scaffoldBackgroundColor: darkBlue,
      colorScheme: const ColorScheme.dark(
        primary: safetyYellow,
        secondary: safetyYellow,
        surface: Color(0xFF002B57),
        error: errorRed,
        onPrimary: darkBlue,
        onSecondary: darkBlue,
        onSurface: white,
        onError: white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkBlue,
        foregroundColor: safetyYellow,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: safetyYellow,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.inter(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          color: safetyYellow,
        ),
        headlineLarge: GoogleFonts.inter(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: white,
        ),
        headlineMedium: GoogleFonts.inter(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: white,
        ),
        titleLarge: GoogleFonts.inter(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: white,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: minFontSize,
          fontWeight: FontWeight.normal,
          color: softWhite,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: minFontSize,
          fontWeight: FontWeight.normal,
          color: softWhite,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: minFontSize,
          fontWeight: FontWeight.bold,
          color: darkBlue,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: safetyYellow,
          foregroundColor: darkBlue,
          minimumSize: const Size(double.infinity, 72),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
          elevation: 4,
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF002B57),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return safetyYellow;
          return Colors.grey;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return safetyYellow.withValues(alpha: 0.4);
          }
          return Colors.grey.withValues(alpha: 0.3);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF002B57),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: safetyYellow, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: safetyYellow.withValues(alpha: 0.5), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: safetyYellow, width: 3),
        ),
        labelStyle: GoogleFonts.inter(fontSize: minFontSize, color: softWhite),
        hintStyle: GoogleFonts.inter(fontSize: minFontSize, color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
    );
  }
}
