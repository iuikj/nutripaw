import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

import 'nutripaw_colors.dart';

abstract final class NutriPawTheme {
  static ThemeData light() {
    return _theme(Brightness.light);
  }

  static ThemeData dark() {
    return _theme(Brightness.dark);
  }

  static ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final theme = FlexThemeData.light(
      colors: const FlexSchemeColor(
        primary: NutriPawColors.primary,
        secondary: NutriPawColors.secondary,
        tertiary: NutriPawColors.accentBlue,
      ),
      useMaterial3: true,
    );

    final colorScheme = ColorScheme.fromSeed(
      seedColor: NutriPawColors.primary,
      brightness: brightness,
    ).copyWith(
      primary: NutriPawColors.primary,
      secondary: NutriPawColors.secondary,
      tertiary: NutriPawColors.accentBlue,
      surface: isDark ? NutriPawColors.surfaceDark : NutriPawColors.surfaceLight,
      error: NutriPawColors.destructive,
    );

    final base = theme.copyWith(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          isDark ? NutriPawColors.backgroundDark : NutriPawColors.backgroundLight,
      textTheme: theme.textTheme.apply(
        bodyColor:
            isDark ? NutriPawColors.textMainDark : NutriPawColors.textMainLight,
        displayColor:
            isDark ? NutriPawColors.textMainDark : NutriPawColors.textMainLight,
      ),
    );

    return base.copyWith(
      appBarTheme: base.appBarTheme.copyWith(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
      ),
      cardTheme: base.cardTheme.copyWith(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NutriPawRadius.lg),
        ),
      ),
    );
  }
}

abstract final class NutriPawRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}
