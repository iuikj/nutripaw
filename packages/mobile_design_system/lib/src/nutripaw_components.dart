import 'package:flutter/material.dart';

import 'nutripaw_colors.dart';
import 'nutripaw_field.dart';
import 'nutripaw_theme.dart';

enum NutriBadgeVariant { neutral, primary, success, warning, destructive, info }

class NutriBadge extends StatelessWidget {
  const NutriBadge({
    required this.label,
    this.icon,
    this.variant = NutriBadgeVariant.neutral,
    super.key,
  });

  final String label;
  final IconData? icon;
  final NutriBadgeVariant variant;

  @override
  Widget build(BuildContext context) {
    final palette = _BadgePalette.resolve(
      Theme.of(context).brightness,
      variant,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(NutriPawRadius.pill),
        border: Border.all(color: palette.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: palette.foreground, size: 14),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: palette.foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NutriSeparator extends StatelessWidget {
  const NutriSeparator({this.height = 1, super.key});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NutriPawColors.borderFor(Theme.of(context).brightness),
        ),
      ),
    );
  }
}

class NutriListRow extends StatelessWidget {
  const NutriListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.enabled = true,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(NutriPawRadius.lg),
        child: Ink(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(NutriPawRadius.lg),
            border: Border.all(
              color: NutriPawColors.borderFor(theme.brightness),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: NutriPawSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: enabled
                              ? NutriPawColors.textMainFor(theme.brightness)
                              : NutriPawColors.textMutedFor(theme.brightness),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: NutriPawColors.textMutedFor(
                              theme.brightness,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: NutriPawSpacing.md),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NutriMetricCard extends StatelessWidget {
  const NutriMetricCard({
    required this.label,
    required this.value,
    this.subtitle,
    this.icon,
    this.accentColor,
    this.progress,
    super.key,
  });

  final String label;
  final String value;
  final String? subtitle;
  final IconData? icon;
  final Color? accentColor;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = accentColor ?? theme.colorScheme.primary;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(NutriPawRadius.card),
        border: Border.all(color: NutriPawColors.borderFor(theme.brightness)),
        boxShadow: NutriPawShadows.soft(context),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (icon != null)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(NutriPawRadius.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(icon, color: accent, size: 18),
                    ),
                  ),
                const Spacer(),
                if (progress != null)
                  SizedBox.square(
                    dimension: 42,
                    child: NutriProgressRing(value: progress!, color: accent),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: NutriPawColors.textMutedFor(theme.brightness),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: NutriPawColors.textMutedFor(theme.brightness),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NutriProgressBar extends StatelessWidget {
  const NutriProgressBar({
    required this.value,
    this.color,
    this.height = 8,
    super.key,
  });

  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = value.clamp(0.0, 1.0).toDouble();
    final fillColor = color ?? theme.colorScheme.primary;

    return ClipRRect(
      borderRadius: BorderRadius.circular(NutriPawRadius.pill),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.70,
              ),
            ),
            FractionallySizedBox(
              widthFactor: clamped,
              alignment: Alignment.centerLeft,
              child: ColoredBox(color: fillColor),
            ),
          ],
        ),
      ),
    );
  }
}

class NutriProgressRing extends StatelessWidget {
  const NutriProgressRing({
    required this.value,
    this.color,
    this.strokeWidth = 5,
    this.child,
    super.key,
  });

  final double value;
  final Color? color;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomPaint(
      painter: _ProgressRingPainter(
        value: value.clamp(0.0, 1.0).toDouble(),
        color: color ?? theme.colorScheme.primary,
        trackColor: theme.colorScheme.surfaceContainerHighest,
        strokeWidth: strokeWidth,
      ),
      child: Center(child: child),
    );
  }
}

class NutriInlineAlert extends StatelessWidget {
  const NutriInlineAlert({
    required this.message,
    this.title,
    this.variant = NutriBadgeVariant.info,
    this.icon,
    super.key,
  });

  final String? title;
  final String message;
  final NutriBadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = _BadgePalette.resolve(theme.brightness, variant);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(NutriPawRadius.lg),
        border: Border.all(color: palette.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon ?? Icons.info_rounded,
              color: palette.foreground,
              size: 20,
            ),
            const SizedBox(width: NutriPawSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: palette.foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.foreground.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NutriStepIndicator extends StatelessWidget {
  const NutriStepIndicator({
    required this.totalSteps,
    required this.currentStep,
    super.key,
  }) : assert(totalSteps > 0),
       assert(currentStep > 0);

  final int totalSteps;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        for (var index = 1; index <= totalSteps; index++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: NutriPawMotion.control,
              height: 6,
              decoration: BoxDecoration(
                color: index <= currentStep
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(NutriPawRadius.pill),
              ),
            ),
          ),
          if (index != totalSteps) const SizedBox(width: NutriPawSpacing.sm),
        ],
      ],
    );
  }
}

class NutriSegmentedOption<T> {
  const NutriSegmentedOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

class NutriSegmentedControl<T> extends StatelessWidget {
  const NutriSegmentedControl({
    required this.options,
    required this.value,
    required this.onChanged,
    this.visualVariant,
    super.key,
  });

  final List<NutriSegmentedOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final NutriPawVisualVariant? visualVariant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedVariant =
        visualVariant ?? NutriPawVisualVariantScope.of(context);
    final outerRadius = resolvedVariant == NutriPawVisualVariant.webParity
        ? NutriPawRadius.lg
        : NutriPawRadius.lg;
    final innerRadius = resolvedVariant == NutriPawVisualVariant.webParity
        ? NutriPawRadius.md
        : NutriPawRadius.md;
    final verticalPadding = resolvedVariant == NutriPawVisualVariant.webParity
        ? 8.0
        : 10.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(outerRadius),
        border: Border.all(color: NutriPawColors.borderFor(theme.brightness)),
        boxShadow: NutriPawShadows.soft(context),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final option in options)
              Expanded(
                child: _SegmentButton<T>(
                  option: option,
                  selected: option.value == value,
                  radius: innerRadius,
                  verticalPadding: verticalPadding,
                  onTap: () => onChanged(option.value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.option,
    required this.selected,
    required this.radius,
    required this.verticalPadding,
    required this.onTap,
  });

  final NutriSegmentedOption<T> option;
  final bool selected;
  final double radius;
  final double verticalPadding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = selected
        ? NutriPawColors.textMainLight
        : NutriPawColors.textMutedFor(theme.brightness);

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: AnimatedContainer(
          duration: NutriPawMotion.control,
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (option.icon != null) ...[
                Icon(option.icon, color: foreground, size: 18),
                const SizedBox(width: NutriPawSpacing.xs),
              ],
              Flexible(
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NutriTagSelect extends StatelessWidget {
  const NutriTagSelect({
    required this.options,
    required this.selectedValues,
    required this.onChanged,
    super.key,
  });

  final List<NutriSelectOption<String>> options;
  final Set<String> selectedValues;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NutriPawSpacing.sm,
      runSpacing: NutriPawSpacing.sm,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(option.label),
            avatar: option.icon == null ? null : Icon(option.icon, size: 16),
            selected: selectedValues.contains(option.value),
            onSelected: option.enabled
                ? (selected) {
                    final next = {...selectedValues};
                    if (selected) {
                      next.add(option.value);
                    } else {
                      next.remove(option.value);
                    }
                    onChanged(next);
                  }
                : null,
          ),
      ],
    );
  }
}

class NutriChipInput extends StatefulWidget {
  const NutriChipInput({
    required this.values,
    required this.onChanged,
    this.label,
    this.hintText = 'Add tag',
    super.key,
  });

  final List<String> values;
  final ValueChanged<List<String>> onChanged;
  final String? label;
  final String hintText;

  @override
  State<NutriChipInput> createState() => _NutriChipInputState();
}

class _NutriChipInputState extends State<NutriChipInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: NutriPawSpacing.sm,
          runSpacing: NutriPawSpacing.sm,
          children: [
            for (final value in widget.values)
              InputChip(
                label: Text(value),
                onDeleted: () {
                  widget.onChanged(
                    widget.values.where((item) => item != value).toList(),
                  );
                },
              ),
          ],
        ),
        if (widget.values.isNotEmpty)
          const SizedBox(height: NutriPawSpacing.sm),
        NutriTextField(
          controller: _controller,
          label: widget.label,
          hintText: widget.hintText,
          textInputAction: TextInputAction.done,
          onSubmitted: _add,
          suffixIcon: IconButton(
            tooltip: 'Add tag',
            onPressed: () => _add(_controller.text),
            icon: const Icon(Icons.add_rounded),
          ),
        ),
      ],
    );
  }

  void _add(String rawValue) {
    final value = rawValue.trim();
    if (value.isEmpty || widget.values.contains(value)) {
      _controller.clear();
      return;
    }
    widget.onChanged([...widget.values, value]);
    _controller.clear();
  }
}

class _BadgePalette {
  const _BadgePalette({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Color border;

  static _BadgePalette resolve(
    Brightness brightness,
    NutriBadgeVariant variant,
  ) {
    final surface = NutriPawColors.surfaceFor(brightness);
    final text = NutriPawColors.textMainFor(brightness);
    final muted = NutriPawColors.textMutedFor(brightness);

    final color = switch (variant) {
      NutriBadgeVariant.primary => NutriPawColors.primary,
      NutriBadgeVariant.success => NutriPawColors.success,
      NutriBadgeVariant.warning => NutriPawColors.warning,
      NutriBadgeVariant.destructive => NutriPawColors.destructive,
      NutriBadgeVariant.info => NutriPawColors.info,
      NutriBadgeVariant.neutral => muted,
    };

    return _BadgePalette(
      background: Color.alphaBlend(color.withValues(alpha: 0.12), surface),
      foreground: variant == NutriBadgeVariant.primary ? text : color,
      border: color.withValues(alpha: 0.28),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.value,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas
      ..drawCircle(center, radius, trackPaint)
      ..drawArc(rect, -1.5708, value * 6.2832, false, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
