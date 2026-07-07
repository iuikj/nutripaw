import 'package:flutter/material.dart';

import 'nutripaw_colors.dart';
import 'nutripaw_theme.dart';

enum NutriButtonVariant { primary, secondary, outline, ghost, destructive }

enum NutriButtonSize { small, medium, large, icon }

class NutriButton extends StatelessWidget {
  const NutriButton({
    required this.child,
    this.onPressed,
    this.icon,
    this.variant = NutriButtonVariant.primary,
    this.size = NutriButtonSize.medium,
    this.visualVariant,
    this.fullWidth = false,
    this.isLoading = false,
    super.key,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final IconData? icon;
  final NutriButtonVariant variant;
  final NutriButtonSize size;
  final NutriPawVisualVariant? visualVariant;
  final bool fullWidth;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final resolvedVariant =
        visualVariant ?? NutriPawVisualVariantScope.of(context);
    final colors = _ButtonColors.resolve(context, variant);
    final enabled = onPressed != null && !isLoading;
    final metrics = _ButtonMetrics.resolve(size, resolvedVariant);

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: metrics.height,
      child: TextButton(
        onPressed: enabled ? onPressed : null,
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size(metrics.minWidth, metrics.height),
          ),
          padding: WidgetStatePropertyAll(metrics.padding),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(metrics.radius),
              side: BorderSide(
                color: enabled ? colors.border : colors.disabledBorder,
              ),
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colors.disabledBackground;
            }
            if (states.contains(WidgetState.pressed)) {
              return colors.pressedBackground;
            }
            return colors.background;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colors.disabledForeground;
            }
            return colors.foreground;
          }),
          overlayColor: WidgetStatePropertyAll(
            colors.foreground.withValues(alpha: 0.08),
          ),
          textStyle: WidgetStatePropertyAll(
            Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        child: AnimatedSwitcher(
          duration: NutriPawMotion.control,
          child: isLoading
              ? SizedBox.square(
                  key: const ValueKey('loading'),
                  dimension: metrics.spinnerSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colors.foreground,
                    ),
                  ),
                )
              : _ButtonContent(
                  key: const ValueKey('content'),
                  icon: icon,
                  fullWidth: fullWidth,
                  child: child,
                ),
        ),
      ),
    );
  }
}

class NutriIconButton extends StatelessWidget {
  const NutriIconButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.variant = NutriButtonVariant.ghost,
    this.visualVariant,
    this.isLoading = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final NutriButtonVariant variant;
  final NutriPawVisualVariant? visualVariant;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: NutriButton(
        onPressed: onPressed,
        variant: variant,
        size: NutriButtonSize.icon,
        visualVariant: visualVariant,
        isLoading: isLoading,
        child: Icon(icon, size: 20),
      ),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.child,
    required this.fullWidth,
    this.icon,
    super.key,
  });

  final Widget child;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    if (icon == null) {
      return child;
    }

    return Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: NutriPawSpacing.sm),
        Flexible(child: child),
      ],
    );
  }
}

class _ButtonMetrics {
  const _ButtonMetrics({
    required this.height,
    required this.minWidth,
    required this.padding,
    required this.radius,
    required this.spinnerSize,
  });

  final double height;
  final double minWidth;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double spinnerSize;

  static _ButtonMetrics resolve(
    NutriButtonSize size,
    NutriPawVisualVariant visualVariant,
  ) {
    if (visualVariant == NutriPawVisualVariant.webParity) {
      return switch (size) {
        NutriButtonSize.small => const _ButtonMetrics(
          height: 36,
          minWidth: 68,
          padding: EdgeInsets.symmetric(horizontal: 12),
          radius: NutriPawRadius.md,
          spinnerSize: 15,
        ),
        NutriButtonSize.medium => const _ButtonMetrics(
          height: 44,
          minWidth: 92,
          padding: EdgeInsets.symmetric(horizontal: 16),
          radius: NutriPawRadius.lg,
          spinnerSize: 18,
        ),
        NutriButtonSize.large => const _ButtonMetrics(
          height: 48,
          minWidth: 112,
          padding: EdgeInsets.symmetric(horizontal: 20),
          radius: NutriPawRadius.lg,
          spinnerSize: 20,
        ),
        NutriButtonSize.icon => const _ButtonMetrics(
          height: 40,
          minWidth: 40,
          padding: EdgeInsets.zero,
          radius: NutriPawRadius.lg,
          spinnerSize: 18,
        ),
      };
    }

    return switch (size) {
      NutriButtonSize.small => const _ButtonMetrics(
        height: 40,
        minWidth: 72,
        padding: EdgeInsets.symmetric(horizontal: 14),
        radius: NutriPawRadius.md,
        spinnerSize: 16,
      ),
      NutriButtonSize.medium => const _ButtonMetrics(
        height: 48,
        minWidth: 96,
        padding: EdgeInsets.symmetric(horizontal: 18),
        radius: NutriPawRadius.pill,
        spinnerSize: 18,
      ),
      NutriButtonSize.large => const _ButtonMetrics(
        height: 54,
        minWidth: 120,
        padding: EdgeInsets.symmetric(horizontal: 22),
        radius: NutriPawRadius.pill,
        spinnerSize: 20,
      ),
      NutriButtonSize.icon => const _ButtonMetrics(
        height: 44,
        minWidth: 44,
        padding: EdgeInsets.zero,
        radius: NutriPawRadius.pill,
        spinnerSize: 18,
      ),
    };
  }
}

class _ButtonColors {
  const _ButtonColors({
    required this.background,
    required this.pressedBackground,
    required this.foreground,
    required this.border,
    required this.disabledBackground,
    required this.disabledForeground,
    required this.disabledBorder,
  });

  final Color background;
  final Color pressedBackground;
  final Color foreground;
  final Color border;
  final Color disabledBackground;
  final Color disabledForeground;
  final Color disabledBorder;

  static _ButtonColors resolve(
    BuildContext context,
    NutriButtonVariant variant,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final border = NutriPawColors.borderFor(theme.brightness);
    final disabledBackground = scheme.surfaceContainerHighest.withValues(
      alpha: 0.60,
    );
    final disabledForeground = NutriPawColors.textMutedFor(
      theme.brightness,
    ).withValues(alpha: 0.70);

    return switch (variant) {
      NutriButtonVariant.primary => _ButtonColors(
        background: NutriPawColors.primary,
        pressedBackground: NutriPawColors.primary.withValues(alpha: 0.82),
        foreground: NutriPawColors.textMainLight,
        border: Colors.transparent,
        disabledBackground: disabledBackground,
        disabledForeground: disabledForeground,
        disabledBorder: Colors.transparent,
      ),
      NutriButtonVariant.secondary => _ButtonColors(
        background: NutriPawColors.secondary,
        pressedBackground: NutriPawColors.secondary.withValues(alpha: 0.78),
        foreground: NutriPawColors.textMainLight,
        border: Colors.transparent,
        disabledBackground: disabledBackground,
        disabledForeground: disabledForeground,
        disabledBorder: Colors.transparent,
      ),
      NutriButtonVariant.outline => _ButtonColors(
        background: Colors.transparent,
        pressedBackground: scheme.surfaceContainerHighest,
        foreground: NutriPawColors.textMainFor(theme.brightness),
        border: border,
        disabledBackground: Colors.transparent,
        disabledForeground: disabledForeground,
        disabledBorder: border.withValues(alpha: 0.45),
      ),
      NutriButtonVariant.ghost => _ButtonColors(
        background: Colors.transparent,
        pressedBackground: scheme.surfaceContainerHighest,
        foreground: NutriPawColors.textMainFor(theme.brightness),
        border: Colors.transparent,
        disabledBackground: Colors.transparent,
        disabledForeground: disabledForeground,
        disabledBorder: Colors.transparent,
      ),
      NutriButtonVariant.destructive => _ButtonColors(
        background: NutriPawColors.destructive,
        pressedBackground: NutriPawColors.destructive.withValues(alpha: 0.84),
        foreground: Colors.white,
        border: Colors.transparent,
        disabledBackground: (isDark ? Colors.red.shade900 : Colors.red.shade100)
            .withValues(alpha: 0.55),
        disabledForeground: disabledForeground,
        disabledBorder: Colors.transparent,
      ),
    };
  }
}
