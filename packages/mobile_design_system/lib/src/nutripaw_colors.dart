import 'package:flutter/material.dart';

abstract final class NutriPawColors {
  static const primary = Color(0xFFA3D9A5);
  static const secondary = Color(0xFFFFE898);
  static const accentBlue = Color(0xFFB2EBF2);
  static const week1 = Color(0xFFC9D6C9);
  static const week2 = Color(0xFFE8DDC8);
  static const week3 = Color(0xFFD9B8A8);
  static const week4 = Color(0xFFB8C4CF);
  static const subagentSoft = Color(0xFFD5C5B8);

  static const backgroundLight = Color(0xFFFAFAF9);
  static const backgroundDark = Color(0xFF1C1C1E);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const surfaceDark = Color(0xFF2C2C2E);
  static const textMainLight = Color(0xFF2D3748);
  static const textMainDark = Color(0xFFF7FAFC);
  static const textMutedLight = Color(0xFF718096);
  static const textMutedDark = Color(0xFFA0AEC0);

  static const info = Color(0xFF2563EB);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const destructive = Color(0xFFDC2626);
  static const borderLight = Color(0xFFE5E7EB);
  static const borderDark = Color(0xFF3A3A3C);

  static Color backgroundFor(Brightness brightness) {
    return brightness == Brightness.dark ? backgroundDark : backgroundLight;
  }

  static Color surfaceFor(Brightness brightness) {
    return brightness == Brightness.dark ? surfaceDark : surfaceLight;
  }

  static Color textMainFor(Brightness brightness) {
    return brightness == Brightness.dark ? textMainDark : textMainLight;
  }

  static Color textMutedFor(Brightness brightness) {
    return brightness == Brightness.dark ? textMutedDark : textMutedLight;
  }

  static Color borderFor(Brightness brightness) {
    return brightness == Brightness.dark ? borderDark : borderLight;
  }
}
