import 'package:flutter/material.dart';

import 'nutripaw_colors.dart';
import 'nutripaw_theme.dart';

class NutriPawCard extends StatelessWidget {
  const NutriPawCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.visualVariant,
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final NutriPawVisualVariant? visualVariant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedVariant =
        visualVariant ?? NutriPawVisualVariantScope.of(context);
    final radius = BorderRadius.circular(
      resolvedVariant == NutriPawVisualVariant.webParity
          ? NutriPawRadius.lg
          : NutriPawRadius.card,
    );
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: radius,
        border: Border.all(
          color: NutriPawColors.borderFor(
            theme.brightness,
          ).withValues(alpha: 0.42),
        ),
        boxShadow: NutriPawShadows.soft(context),
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) {
      return content;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(borderRadius: radius, onTap: onTap, child: content),
    );
  }
}
