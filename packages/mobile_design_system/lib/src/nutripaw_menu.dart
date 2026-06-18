import 'package:flutter/material.dart';

import 'nutripaw_button.dart';
import 'nutripaw_colors.dart';
import 'nutripaw_sheet.dart';
import 'nutripaw_theme.dart';

class NutriActionItem {
  const NutriActionItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.destructive = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onSelected;
  final IconData? icon;
  final bool destructive;
  final bool enabled;
}

Future<void> showNutriActionSheet({
  required BuildContext context,
  required List<NutriActionItem> actions,
  String? title,
  String? subtitle,
}) {
  return showNutriSheet<void>(
    context: context,
    title: title,
    subtitle: subtitle,
    builder: (sheetContext) {
      return NutriActionList(
        actions: actions,
        onSelected: (action) {
          Navigator.of(sheetContext).pop();
          action.onSelected();
        },
      );
    },
  );
}

class NutriActionMenuButton extends StatelessWidget {
  const NutriActionMenuButton({
    required this.actions,
    this.title,
    this.subtitle,
    this.tooltip = 'Open actions',
    this.icon = Icons.more_horiz_rounded,
    super.key,
  });

  final List<NutriActionItem> actions;
  final String? title;
  final String? subtitle;
  final String tooltip;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return NutriIconButton(
      icon: icon,
      tooltip: tooltip,
      onPressed: () {
        showNutriActionSheet(
          context: context,
          title: title,
          subtitle: subtitle,
          actions: actions,
        );
      },
    );
  }
}

class NutriActionList extends StatelessWidget {
  const NutriActionList({required this.actions, this.onSelected, super.key});

  final List<NutriActionItem> actions;
  final ValueChanged<NutriActionItem>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < actions.length; index++) ...[
          _ActionTile(
            action: actions[index],
            onTap: actions[index].enabled
                ? () => onSelected?.call(actions[index])
                : null,
          ),
          if (index != actions.length - 1)
            const SizedBox(height: NutriPawSpacing.xs),
        ],
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.action, this.onTap});

  final NutriActionItem action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = action.destructive
        ? NutriPawColors.destructive
        : NutriPawColors.textMainFor(theme.brightness);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NutriPawRadius.lg),
        child: Ink(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.42,
            ),
            borderRadius: BorderRadius.circular(NutriPawRadius.lg),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                if (action.icon != null) ...[
                  Icon(action.icon, color: color, size: 21),
                  const SizedBox(width: NutriPawSpacing.md),
                ],
                Expanded(
                  child: Text(
                    action.label,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: action.enabled
                          ? color
                          : NutriPawColors.textMutedFor(theme.brightness),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
