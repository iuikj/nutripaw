import 'package:flutter/material.dart';

import 'nutripaw_colors.dart';
import 'nutripaw_theme.dart';

enum NutriSkeletonShape { rectangle, circle }

class NutriSkeleton extends StatefulWidget {
  const NutriSkeleton({
    this.width = double.infinity,
    this.height = 16,
    this.radius = NutriPawRadius.lg,
    this.shape = NutriSkeletonShape.rectangle,
    super.key,
  });

  const NutriSkeleton.circle({required double size, super.key})
    : width = size,
      height = size,
      radius = NutriPawRadius.pill,
      shape = NutriSkeletonShape.circle;

  final double width;
  final double height;
  final double radius;
  final NutriSkeletonShape shape;

  @override
  State<NutriSkeleton> createState() => _NutriSkeletonState();
}

class _NutriSkeletonState extends State<NutriSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    final disableAnimations = media?.disableAnimations ?? false;
    final theme = Theme.of(context);
    final base = theme.brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    final highlight = theme.brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.white.withValues(alpha: 0.80);

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final value = disableAnimations ? 0.0 : _controller.value;
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: widget.shape == NutriSkeletonShape.circle
                  ? null
                  : BorderRadius.circular(widget.radius),
              shape: widget.shape == NutriSkeletonShape.circle
                  ? BoxShape.circle
                  : BoxShape.rectangle,
              gradient: LinearGradient(
                begin: Alignment(-1.2 + value * 2.4, 0),
                end: Alignment(-0.2 + value * 2.4, 0),
                colors: [base, highlight, base],
              ),
            ),
          );
        },
      ),
    );
  }
}

class NutriSkeletonText extends StatelessWidget {
  const NutriSkeletonText({
    this.lines = 3,
    this.spacing = NutriPawSpacing.sm,
    super.key,
  });

  final int lines;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < lines; index++) ...[
          FractionallySizedBox(
            widthFactor: index == lines - 1 ? 0.68 : 1,
            child: const NutriSkeleton(height: 12, radius: NutriPawRadius.pill),
          ),
          if (index != lines - 1) SizedBox(height: spacing),
        ],
      ],
    );
  }
}

class NutriAvatarRowSkeleton extends StatelessWidget {
  const NutriAvatarRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        NutriSkeleton.circle(size: 44),
        SizedBox(width: NutriPawSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NutriSkeleton(
                width: 120,
                height: 14,
                radius: NutriPawRadius.pill,
              ),
              SizedBox(height: NutriPawSpacing.sm),
              NutriSkeleton(
                width: 180,
                height: 12,
                radius: NutriPawRadius.pill,
              ),
            ],
          ),
        ),
        SizedBox(width: NutriPawSpacing.md),
        NutriSkeleton(width: 64, height: 32, radius: NutriPawRadius.md),
      ],
    );
  }
}

class NutriLoadingSpinner extends StatelessWidget {
  const NutriLoadingSpinner({this.label, this.size = 28, super.key});

  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final spinner = SizedBox.square(
      dimension: size,
      child: const CircularProgressIndicator(strokeWidth: 3),
    );

    if (label == null) {
      return spinner;
    }

    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        spinner,
        const SizedBox(height: NutriPawSpacing.sm),
        Text(
          label!,
          style: theme.textTheme.bodySmall?.copyWith(
            color: NutriPawColors.textMutedFor(theme.brightness),
          ),
        ),
      ],
    );
  }
}
