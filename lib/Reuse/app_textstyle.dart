import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {

  static TextStyle title({
    double? fontSize,
    FontWeight fontWeight = FontWeight.bold,
    Color color = const Color(0xFF000000),
  }) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle body({
    double? fontSize,
    FontWeight fontWeight = FontWeight.bold,
    Color color = const Color(0xFF000000),
    TextDecoration? decoration,
    double? letterSpacing,
    double? height,

  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      decoration: decoration,
      letterSpacing: letterSpacing,
      height: height,
    );
  }


}
