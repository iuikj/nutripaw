import 'package:flutter/material.dart';

import 'nutripaw_button.dart';
import 'nutripaw_colors.dart';
import 'nutripaw_theme.dart';

Future<T?> showNutriSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  String? subtitle,
  List<Widget> actions = const [],
  bool busy = false,
  bool scrollable = true,
  bool showDragHandle = true,
  double maxHeightFactor = 0.92,
  bool draggable = false,
  double minChildSize = 0.48,
  double initialChildSize = 0.9,
  bool showCloseButton = false,
  NutriPawVisualVariant? visualVariant,
  bool? useRootNavigator,
}) {
  final resolvedVariant =
      visualVariant ?? NutriPawVisualVariantScope.maybeOf(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useRootNavigator:
        useRootNavigator ?? resolvedVariant == NutriPawVisualVariant.webParity,
    useSafeArea: true,
    isDismissible: !busy,
    enableDrag: !busy,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.38),
    builder: (sheetContext) {
      return NutriSheet(
        title: title,
        subtitle: subtitle,
        actions: actions,
        busy: busy,
        scrollable: scrollable,
        showDragHandle: showDragHandle,
        maxHeightFactor: maxHeightFactor,
        draggable: draggable,
        minChildSize: minChildSize,
        initialChildSize: initialChildSize,
        showCloseButton: showCloseButton,
        visualVariant: resolvedVariant,
        child: builder(sheetContext),
      );
    },
  );
}

class NutriSheet extends StatelessWidget {
  const NutriSheet({
    required this.child,
    this.title,
    this.subtitle,
    this.actions = const [],
    this.busy = false,
    this.scrollable = true,
    this.showDragHandle = true,
    this.maxHeightFactor = 0.92,
    this.draggable = false,
    this.minChildSize = 0.48,
    this.initialChildSize = 0.9,
    this.showCloseButton = false,
    this.visualVariant,
    super.key,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final List<Widget> actions;
  final bool busy;
  final bool scrollable;
  final bool showDragHandle;
  final double maxHeightFactor;
  final bool draggable;
  final double minChildSize;
  final double initialChildSize;
  final bool showCloseButton;
  final NutriPawVisualVariant? visualVariant;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * maxHeightFactor;
    final bottomInset = media.viewInsets.bottom;
    final maxChildSize = maxHeightFactor.clamp(0.2, 1.0).toDouble();
    final minSize = minChildSize.clamp(0.2, maxChildSize).toDouble();
    final initialSize = initialChildSize
        .clamp(minSize, maxChildSize)
        .toDouble();

    return PopScope(
      canPop: !busy,
      child: AnimatedPadding(
        duration: NutriPawMotion.sheet,
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: draggable
            ? DraggableScrollableSheet(
                expand: false,
                minChildSize: minSize,
                initialChildSize: initialSize,
                maxChildSize: maxChildSize,
                builder: (context, scrollController) {
                  return SizedBox.expand(
                    child: _SheetFrame(
                      title: title,
                      subtitle: subtitle,
                      actions: actions,
                      scrollable: scrollable,
                      showDragHandle: showDragHandle,
                      showCloseButton: showCloseButton,
                      visualVariant: visualVariant,
                      scrollController: scrollController,
                      child: child,
                    ),
                  );
                },
              )
            : Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: _SheetFrame(
                    title: title,
                    subtitle: subtitle,
                    actions: actions,
                    scrollable: scrollable,
                    showDragHandle: showDragHandle,
                    showCloseButton: showCloseButton,
                    visualVariant: visualVariant,
                    child: child,
                  ),
                ),
              ),
      ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.child,
    required this.actions,
    required this.scrollable,
    required this.showDragHandle,
    required this.showCloseButton,
    this.visualVariant,
    this.title,
    this.subtitle,
    this.scrollController,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final List<Widget> actions;
  final bool scrollable;
  final bool showDragHandle;
  final bool showCloseButton;
  final NutriPawVisualVariant? visualVariant;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedVariant =
        visualVariant ?? NutriPawVisualVariantScope.of(context);
    final frameRadius = resolvedVariant == NutriPawVisualVariant.webParity
        ? NutriPawRadius.xl
        : NutriPawRadius.xl;
    final bodyPadding = resolvedVariant == NutriPawVisualVariant.webParity
        ? const EdgeInsets.fromLTRB(24, 6, 24, 18)
        : const EdgeInsets.fromLTRB(20, 8, 20, 20);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(frameRadius)),
        border: Border.all(color: NutriPawColors.borderFor(theme.brightness)),
        boxShadow: NutriPawShadows.medium(context),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(frameRadius)),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDragHandle || showCloseButton)
                _SheetTopBar(
                  showDragHandle: showDragHandle,
                  showCloseButton: showCloseButton,
                ),
              if (title != null || subtitle != null)
                _SheetHeader(title: title, subtitle: subtitle),
              Flexible(
                child: scrollable
                    ? SingleChildScrollView(
                        controller: scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: bodyPadding,
                        child: child,
                      )
                    : Padding(padding: bodyPadding, child: child),
              ),
              if (actions.isNotEmpty)
                _SheetFooter(actions: actions, visualVariant: resolvedVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetTopBar extends StatelessWidget {
  const _SheetTopBar({
    required this.showDragHandle,
    required this.showCloseButton,
  });

  final bool showDragHandle;
  final bool showCloseButton;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showDragHandle) const _SheetHandle(),
          if (showCloseButton)
            Positioned(
              top: 2,
              right: 14,
              child: IconButton(
                tooltip: '关闭',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
        ],
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Container(
        width: 42,
        height: 5,
        decoration: BoxDecoration(
          color: NutriPawColors.textMutedFor(
            theme.brightness,
          ).withValues(alpha: 0.36),
          borderRadius: BorderRadius.circular(NutriPawRadius.pill),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({this.title, this.subtitle});

  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Text(
              title!,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          if (subtitle != null) ...[
            const SizedBox(height: NutriPawSpacing.xs),
            Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: NutriPawColors.textMutedFor(theme.brightness),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SheetFooter extends StatelessWidget {
  const _SheetFooter({required this.actions, required this.visualVariant});

  final List<Widget> actions;
  final NutriPawVisualVariant visualVariant;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomPadding = media.viewPadding.bottom > 0 ? 8.0 : 16.0;
    final horizontalPadding = visualVariant == NutriPawVisualVariant.webParity
        ? 24.0
        : 20.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: NutriPawColors.borderFor(Theme.of(context).brightness),
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          12,
          horizontalPadding,
          bottomPadding,
        ),
        child: Row(
          children: [
            for (var index = 0; index < actions.length; index++) ...[
              Expanded(child: actions[index]),
              if (index != actions.length - 1)
                const SizedBox(width: NutriPawSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

class NutriSheetCloseButton extends StatelessWidget {
  const NutriSheetCloseButton({this.label = '取消', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return NutriButton(
      variant: NutriButtonVariant.ghost,
      onPressed: () => Navigator.of(context).maybePop(),
      child: Text(label),
    );
  }
}
