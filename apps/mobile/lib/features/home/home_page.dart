import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import 'home_state.dart';
import 'home_view_model.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeViewModelProvider);
    return NutriScaffold(
      header: NutriHeader(
        title: 'NutriPaw',
        subtitle: 'Today nutrition and care',
        right: NutriIconButton(
          icon: Icons.auto_awesome_rounded,
          tooltip: 'Create plan',
          onPressed: () => context.go('/plan/create'),
        ),
      ),
      body: home.when(
        loading: () => const PageSkeleton(),
        error: (error, _) => MainTabContent(
          child: NutriInlineAlert(
            title: 'Home unavailable',
            message: error.toString(),
            variant: NutriBadgeVariant.destructive,
          ),
        ),
        data: (state) => _HomeContent(state: state),
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = state.selectedPet;
    return MainTabContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.errorMessage != null) ...[
            NutriInlineAlert(
              message: state.errorMessage!,
              variant: NutriBadgeVariant.warning,
            ),
            const SizedBox(height: NutriPawSpacing.md),
          ],
          if (pet == null)
            EmptyStateCard(
              icon: Icons.pets_rounded,
              title: 'No pets yet',
              message: 'Create a pet profile before planning meals.',
              action: NutriButton(
                icon: Icons.add_rounded,
                onPressed: () => context.go('/profile'),
                child: const Text('Add pet'),
              ),
            )
          else ...[
            _PetHeader(state: state, pet: pet),
            const SizedBox(height: NutriPawSpacing.lg),
            _CalendarPreview(state: state),
            const SizedBox(height: NutriPawSpacing.lg),
            _NutritionSummaryCard(summary: state.nutritionSummary),
            const SizedBox(height: NutriPawSpacing.lg),
            _MealList(state: state),
            const SizedBox(height: NutriPawSpacing.lg),
            _PlanCta(pet: pet),
          ],
        ],
      ),
    );
  }
}

class _PetHeader extends ConsumerWidget {
  const _PetHeader({required this.state, required this.pet});

  final HomeState state;
  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PetSummaryRow(
            pet: pet,
            trailing: NutriBadge(
              label: pet.hasPlan ? 'Plan active' : 'Needs plan',
              variant: pet.hasPlan
                  ? NutriBadgeVariant.success
                  : NutriBadgeVariant.warning,
            ),
            onTap: () async {
              final selected = await showNutriPetSelectorSheet(
                context: context,
                pets: [
                  for (final pet in state.pets)
                    NutriPetOption(
                      id: pet.id,
                      name: pet.name,
                      subtitle: pet.subtitle,
                      speciesIcon: pet.type == 'cat'
                          ? Icons.pets_rounded
                          : Icons.cruelty_free_rounded,
                    ),
                ],
                selectedPetId: state.selectedPetId,
              );
              if (selected != null) {
                await ref
                    .read(homeViewModelProvider.notifier)
                    .selectPet(selected);
              }
            },
          ),
          const SizedBox(height: NutriPawSpacing.md),
          Row(
            children: [
              Expanded(
                child: NutriMetricCard(
                  label: 'Latest weight',
                  value: state.latestWeight == null
                      ? '--'
                      : '${state.latestWeight!.weight.toStringAsFixed(1)} kg',
                  subtitle: state.latestWeight?.recordedDate,
                  icon: Icons.monitor_weight_rounded,
                ),
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              Expanded(
                child: NutriMetricCard(
                  label: 'Meals done',
                  value:
                      '${state.meals.where((meal) => meal.isCompleted).length}/${state.meals.length}',
                  progress: state.meals.isEmpty
                      ? 0
                      : state.meals.where((meal) => meal.isCompleted).length /
                            state.meals.length,
                  icon: Icons.check_circle_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriButton(
            fullWidth: true,
            variant: NutriButtonVariant.outline,
            icon: Icons.add_chart_rounded,
            onPressed: () => _recordWeight(context, ref),
            child: const Text('Record weight'),
          ),
        ],
      ),
    );
  }

  Future<void> _recordWeight(BuildContext context, WidgetRef ref) async {
    final pet = state.selectedPet;
    final record = await showNutriWeightRecordSheet(
      context: context,
      initialValue: state.latestWeight == null
          ? null
          : NutriWeightRecordData(
              weightKg: state.latestWeight!.weight,
              date:
                  DateTime.tryParse(state.latestWeight!.recordedDate) ??
                  DateTime.now(),
              note: state.latestWeight!.notes,
            ),
      petName: pet?.name,
      petSubtitle: pet?.breed ?? pet?.type,
    );
    if (record == null) {
      return;
    }
    await ref
        .read(homeViewModelProvider.notifier)
        .recordWeight(
          weight: record.weightKg,
          date: record.date,
          notes: record.note,
        );
    if (context.mounted) {
      NutriToast.show(
        context,
        'Weight entry saved.',
        variant: NutriToastVariant.success,
        id: 'home-weight',
      );
    }
  }
}

class _CalendarPreview extends ConsumerWidget {
  const _CalendarPreview({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = List<DateTime>.generate(
      7,
      (index) => DateTime.now().add(Duration(days: index - 2)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'This week',
          subtitle: 'Tap a day to preview meals.',
          trailing: NutriButton(
            size: NutriButtonSize.small,
            variant: NutriButtonVariant.ghost,
            onPressed: () => context.go('/calendar'),
            child: const Text('Calendar'),
          ),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: NutriPawSpacing.sm),
            itemBuilder: (context, index) {
              final day = days[index];
              final selected =
                  formatApiDate(day) == formatApiDate(state.selectedDate);
              return _DayChip(
                date: day,
                selected: selected,
                onTap: () =>
                    ref.read(homeViewModelProvider.notifier).selectDate(day),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NutriPawRadius.lg),
      child: Ink(
        width: 64,
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(NutriPawRadius.lg),
          border: Border.all(color: NutriPawColors.borderFor(theme.brightness)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _weekday(date),
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${date.day}',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _weekday(DateTime value) {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return labels[value.weekday - 1];
  }
}

class _NutritionSummaryCard extends StatelessWidget {
  const _NutritionSummaryCard({required this.summary});

  final NutritionSummary summary;

  @override
  Widget build(BuildContext context) {
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Nutrition progress',
            subtitle: 'Today against the active plan.',
          ),
          const SizedBox(height: NutriPawSpacing.md),
          Row(
            children: [
              SizedBox.square(
                dimension: 76,
                child: NutriProgressRing(
                  value: summary.calorieProgress,
                  child: Text('${(summary.calorieProgress * 100).round()}%'),
                ),
              ),
              const SizedBox(width: NutriPawSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MacroRow(label: 'Protein', macro: summary.protein),
                    _MacroRow(label: 'Fat', macro: summary.fat),
                    _MacroRow(label: 'Carbs', macro: summary.carbs),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({required this.label, required this.macro});

  final String label;
  final NutritionMacro macro;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: NutriPawSpacing.sm),
      child: Row(
        children: [
          SizedBox(width: 58, child: Text(label)),
          Expanded(child: NutriProgressBar(value: macro.progress)),
          const SizedBox(width: NutriPawSpacing.sm),
          Text('${macro.consumed.round()}/${macro.target.round()}g'),
        ],
      ),
    );
  }
}

class _MealList extends ConsumerWidget {
  const _MealList({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.meals.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.restaurant_rounded,
        title: 'No meals for this day',
        message: 'Create a plan or choose another calendar day.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Meals',
          subtitle: formatDisplayDate(state.selectedDate),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        for (final meal in state.meals) ...[
          NutriMealCard(
            title: meal.name,
            mealType: mealTypeLabel(meal.type),
            calories: meal.calories == null
                ? '-- kcal'
                : '${meal.calories!.round()} kcal',
            subtitle: meal.description,
            completed: meal.isCompleted,
            onToggleComplete: (value) async {
              await ref
                  .read(homeViewModelProvider.notifier)
                  .toggleMeal(meal.id, value);
              if (context.mounted) {
                NutriToast.show(
                  context,
                  value ? 'Meal completed.' : 'Meal reopened.',
                  variant: NutriToastVariant.success,
                  id: 'home-meal-${meal.id}',
                );
              }
            },
            onTap: () => showNutriPlanMealDetailSheet(
              context: context,
              meal: NutriPlanMealDetail(
                title: meal.name,
                summary: meal.description ?? meal.aiTip ?? 'Meal detail',
                ingredients: meal.foodItems,
                nutrition: {
                  for (final entry in meal.nutritionData.entries)
                    if (entry.value is num)
                      entry.key: (entry.value as num).toDouble(),
                },
              ),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.sm),
        ],
      ],
    );
  }
}

class _PlanCta extends StatelessWidget {
  const _PlanCta({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    return NutriPawCard(
      child: Row(
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: NutriPawSpacing.md),
          Expanded(
            child: Text(
              pet.hasPlan
                  ? 'Tune ${pet.name}\'s current plan'
                  : 'Create ${pet.name}\'s first plan',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: NutriPawSpacing.sm),
          NutriButton(
            size: NutriButtonSize.small,
            onPressed: () => context.go('/plan/create'),
            child: const Text('Plan'),
          ),
        ],
      ),
    );
  }
}
