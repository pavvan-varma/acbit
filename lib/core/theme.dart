import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AcbitTheme {
  // Use a strictly restrained palette: Grayscale with a single accent
  static const Color accent = Color(0xFF000000); // Black for extreme restraint
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceLight = Color(0xFFF5F5F7); // Apple-esque light gray
  static const Color surfaceDark = Color(0xFF1C1C1E);

  static ThemeData light() {
    return _buildTheme(Brightness.light);
  }

  static ThemeData dark() {
    return _buildTheme(Brightness.dark);
  }

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
      surface: isDark ? backgroundDark : backgroundLight,
      onSurface: isDark ? Colors.white : Colors.black,
      primary: isDark ? Colors.white : Colors.black,
      secondary: isDark ? Colors.white60 : Colors.black54,
    );

    final baseTextTheme = isDark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    // Inter is a high-grade replacement for LINE Seed Sans if not available
    final textTheme = GoogleFonts.interTextTheme(baseTextTheme).copyWith(
      displayLarge: GoogleFonts.inter(
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
      ),
      headlineMedium: GoogleFonts.inter(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
      ),
      titleMedium: GoogleFonts.inter(fontWeight: FontWeight.w500),
      bodyMedium: GoogleFonts.inter(fontWeight: FontWeight.w400, height: 1.5),
      labelMedium: GoogleFonts.inter(
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark ? backgroundDark : backgroundLight,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? backgroundDark : backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          color: isDark ? Colors.white : Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black,
          size: 20,
        ),
      ),
      dividerTheme: DividerThemeData(
        thickness: 0.5,
        color: isDark ? Colors.white10 : Colors.black12,
      ),
      iconTheme: IconThemeData(
        color: isDark ? Colors.white : Colors.black,
        size: 24,
      ),
    );
  }
}
