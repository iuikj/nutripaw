import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

import 'nutripaw_colors.dart';

enum NutriPawVisualVariant { standard, webParity }

class NutriPawVisualVariantScope extends InheritedWidget {
  const NutriPawVisualVariantScope({
    required this.variant,
    required super.child,
    super.key,
  });

  final NutriPawVisualVariant variant;

  static NutriPawVisualVariant of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<NutriPawVisualVariantScope>()
            ?.variant ??
        NutriPawVisualVariant.standard;
  }

  static NutriPawVisualVariant maybeOf(BuildContext context) {
    return context
            .getInheritedWidgetOfExactType<NutriPawVisualVariantScope>()
            ?.variant ??
        NutriPawVisualVariant.standard;
  }

  @override
  bool updateShouldNotify(covariant NutriPawVisualVariantScope oldWidget) {
    return oldWidget.variant != variant;
  }
}

abstract final class NutriPawTheme {
  static ThemeData light({String? fontFamily}) {
    return _theme(Brightness.light, fontFamily: fontFamily);
  }

  static ThemeData dark({String? fontFamily}) {
    return _theme(Brightness.dark, fontFamily: fontFamily);
  }

  static ThemeData _theme(Brightness brightness, {String? fontFamily}) {
    final isDark = brightness == Brightness.dark;
    final theme = FlexThemeData.light(
      colors: const FlexSchemeColor(
        primary: NutriPawColors.primary,
        secondary: NutriPawColors.secondary,
        tertiary: NutriPawColors.accentBlue,
      ),
      useMaterial3: true,
    );

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: NutriPawColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: NutriPawColors.primary,
          secondary: NutriPawColors.secondary,
          tertiary: NutriPawColors.accentBlue,
          surface: isDark
              ? NutriPawColors.surfaceDark
              : NutriPawColors.surfaceLight,
          error: NutriPawColors.destructive,
        );

    final textTheme = theme.textTheme
        .apply(
          bodyColor: isDark
              ? NutriPawColors.textMainDark
              : NutriPawColors.textMainLight,
          displayColor: isDark
              ? NutriPawColors.textMainDark
              : NutriPawColors.textMainLight,
        )
        .apply(fontFamily: fontFamily);

    final base = theme.copyWith(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark
          ? NutriPawColors.backgroundDark
          : NutriPawColors.backgroundLight,
      textTheme: textTheme,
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
  static const card = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const pill = 999.0;
}

abstract final class NutriPawSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
}

abstract final class NutriPawMotion {
  static const press = Duration(milliseconds: 100);
  static const control = Duration(milliseconds: 180);
  static const sheet = Duration(milliseconds: 300);
  static const progress = Duration(milliseconds: 500);
}

abstract final class NutriPawShadows {
  static List<BoxShadow> soft(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.05),
        blurRadius: 20,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static List<BoxShadow> medium(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.10),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ];
  }

  static List<BoxShadow> glow(Color color) {
    return [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 15)];
  }
}
