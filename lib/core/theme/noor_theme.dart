import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NoorTheme {
  NoorTheme._();

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: GoogleFonts.outfit().fontFamily,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF9BF0CE),
        secondary: Color(0xFFFFE08A),
        surface: Color(0x1FFFFFFF),
        error: Color(0xFFFF9F5A),
      ),
    );
  }

  static TextStyle arabic({
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w400,
    Color color = Colors.white,
    double height = 1.9,
  }) {
    return GoogleFonts.amiri(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static TextStyle outfit({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w400,
    Color color = Colors.white,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.outfit(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }
}
