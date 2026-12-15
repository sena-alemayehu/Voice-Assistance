import 'package:flutter/material.dart';

/// The Vocax colour palette: white / light blue surfaces, deep navy text,
/// electric blue and a subtle purple accent.
class AppColors {
  AppColors._();

  static const Color navy = Color(0xFF0B1020);
  static const Color electricBlue = Color(0xFF3D7BFF);
  static const Color purple = Color(0xFF7B5CFF);
  static const Color cyan = Color(0xFF12D8F5);

  static const Color lightTop = Color(0xFFEAEEFF);
  static const Color lightBottom = Color(0xFFF8F9FF);
  static const Color darkTop = Color(0xFF0D1530);
  static const Color darkBottom = Color(0xFF060B18);
  static const Color darkSurface = Color(0xFF111A30);

  static const Color mutedLight = Color(0xFF5B6479);
  static const Color mutedDark = Color(0xFF9AA4BD);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [electricBlue, purple],
  );
}
