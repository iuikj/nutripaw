import 'package:flutter/material.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

class MainTabContent extends StatelessWidget {
  const MainTabContent({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: child,
          ),
        );
      },
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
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
        if (trailing != null) ...[
          const SizedBox(width: NutriPawSpacing.sm),
          trailing!,
        ],
      ],
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 42, color: theme.colorScheme.primary),
          const SizedBox(height: NutriPawSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: NutriPawSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: NutriPawColors.textMutedFor(theme.brightness),
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: NutriPawSpacing.lg),
            action!,
          ],
        ],
      ),
    );
  }
}

class PageSkeleton extends StatelessWidget {
  const PageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const MainTabContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NutriAvatarRowSkeleton(),
          SizedBox(height: NutriPawSpacing.lg),
          NutriSkeleton(height: 124, radius: NutriPawRadius.lg),
          SizedBox(height: NutriPawSpacing.md),
          NutriSkeleton(height: 88, radius: NutriPawRadius.lg),
          SizedBox(height: NutriPawSpacing.md),
          NutriSkeleton(height: 88, radius: NutriPawRadius.lg),
        ],
      ),
    );
  }
}

class PetSummaryRow extends StatelessWidget {
  const PetSummaryRow({
    required this.pet,
    this.trailing,
    this.onTap,
    super.key,
  });

  final Pet pet;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return NutriListRow(
      title: pet.name,
      subtitle: pet.subtitle,
      leading: NutriPetAvatar(
        name: pet.name,
        icon: pet.type == 'cat'
            ? Icons.pets_rounded
            : Icons.cruelty_free_rounded,
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

String formatDisplayDate(DateTime value) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[value.month - 1]} ${value.day}';
}

String mealTypeLabel(String type) {
  return switch (type) {
    'breakfast' => 'Breakfast',
    'lunch' => 'Lunch',
    'dinner' => 'Dinner',
    'snack' => 'Snack',
    _ => 'Meal',
  };
}

IconData categoryIcon(String category) {
  return switch (category) {
    'feeding' => Icons.restaurant_rounded,
    'health' => Icons.health_and_safety_rounded,
    'grooming' => Icons.content_cut_rounded,
    'shopping' => Icons.shopping_bag_rounded,
    _ => Icons.event_note_rounded,
  };
}
