import 'package:flutter/material.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

class NutriScaffold extends StatelessWidget {
  const NutriScaffold({
    required this.body,
    this.header,
    this.footer,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24),
    this.scrollable = true,
    this.floatingActionButton,
    super.key,
  });

  final Widget body;
  final Widget? header;
  final Widget? footer;
  final EdgeInsetsGeometry padding;
  final bool scrollable;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final visualVariant = NutriPawVisualVariantScope.of(context);
    final resolvedPadding = visualVariant == NutriPawVisualVariant.webParity
        ? const EdgeInsets.fromLTRB(20, 10, 20, 22)
        : padding;
    final content = scrollable
        ? ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: resolvedPadding,
            children: [body],
          )
        : Padding(padding: resolvedPadding, child: body);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      floatingActionButton: floatingActionButton,
      body: Column(
        children: [
          if (header != null) header!,
          Expanded(child: content),
          if (footer != null) SafeArea(top: false, child: footer!),
        ],
      ),
    );
  }
}

class NutriHeader extends StatelessWidget {
  const NutriHeader({
    required this.title,
    this.subtitle,
    this.onBack,
    this.left,
    this.right,
    this.bottom,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? left;
  final Widget? right;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visualVariant = NutriPawVisualVariantScope.of(context);
    final top =
        MediaQuery.paddingOf(context).top +
        (visualVariant == NutriPawVisualVariant.webParity ? 10 : 12);

    return DecoratedBox(
      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor),
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, top, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (onBack != null)
                  NutriIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: '返回',
                    onPressed: onBack,
                  )
                else
                  const SizedBox(width: 8),
                const SizedBox(width: 4),
                Expanded(
                  child:
                      left ??
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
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
                if (right != null) ...[const SizedBox(width: 12), right!],
              ],
            ),
            if (bottom != null) ...[const SizedBox(height: 12), bottom!],
          ],
        ),
      ),
    );
  }
}

class NutriBottomNavItem {
  const NutriBottomNavItem({
    required this.path,
    required this.label,
    required this.icon,
    this.activePaths = const [],
  });

  final String path;
  final String label;
  final IconData icon;
  final List<String> activePaths;
}

class NutriBottomNav extends StatelessWidget {
  const NutriBottomNav({
    required this.items,
    required this.currentPath,
    required this.onSelected,
    this.planIndex = 2,
    super.key,
  }) : assert(items.length == 5);

  final List<NutriBottomNavItem> items;
  final String currentPath;
  final ValueChanged<NutriBottomNavItem> onSelected;
  final int planIndex;

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (keyboardOpen) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final visualVariant = NutriPawVisualVariantScope.of(context);
    final radius = visualVariant == NutriPawVisualVariant.webParity
        ? NutriPawRadius.xl
        : NutriPawRadius.xl;
    final padding = visualVariant == NutriPawVisualVariant.webParity
        ? const EdgeInsets.fromLTRB(10, 6, 10, 7)
        : const EdgeInsets.fromLTRB(10, 8, 10, 8);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
        boxShadow: NutriPawShadows.soft(context),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: padding,
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: _BottomNavButton(
                    item: items[index],
                    selected: _isSelected(items[index]),
                    prominent: index == planIndex,
                    onTap: () => onSelected(items[index]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isSelected(NutriBottomNavItem item) {
    final paths = [item.path, ...item.activePaths];
    if (item.path == '/') {
      return currentPath == '/';
    }
    return paths.any(
      (path) => currentPath == path || currentPath.startsWith('$path/'),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  const _BottomNavButton({
    required this.item,
    required this.selected,
    required this.prominent,
    required this.onTap,
  });

  final NutriBottomNavItem item;
  final bool selected;
  final bool prominent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : NutriPawColors.textMutedFor(theme.brightness);

    if (prominent) {
      final prominentBackground = NutriPawColors.textMainFor(theme.brightness);
      return Semantics(
        button: true,
        selected: selected,
        label: item.label,
        child: InkResponse(
          onTap: onTap,
          radius: 34,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.translate(
                offset: const Offset(0, -10),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: prominentBackground,
                    borderRadius: BorderRadius.circular(NutriPawRadius.pill),
                    boxShadow: NutriPawShadows.medium(context),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Icon(
                      item.icon,
                      color: theme.colorScheme.surface,
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 0),
              Text(
                item.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected
                      ? theme.colorScheme.primary
                      : NutriPawColors.textMutedFor(theme.brightness),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NutriPawRadius.lg),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, color: color),
            const SizedBox(height: 3),
            Text(
              item.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
