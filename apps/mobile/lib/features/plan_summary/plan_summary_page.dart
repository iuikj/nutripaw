import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../../auth/auth_controller.dart';
import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import 'plan_summary_state.dart';
import 'plan_summary_view_model.dart';

class PlanSummaryPage extends ConsumerWidget {
  const PlanSummaryPage({this.planId, super.key});

  final String? planId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(planSummaryViewModelProvider(planId));
    return NutriScaffold(
      header: NutriHeader(
        title: 'Plan Summary',
        subtitle: planId == null ? 'Generated preview' : 'Plan $planId',
        right: NutriIconButton(
          icon: Icons.add_rounded,
          tooltip: 'Create another plan',
          onPressed: () => context.go('/plan/create'),
        ),
      ),
      body: summary.when(
        loading: () => const PageSkeleton(),
        error: (error, _) => MainTabContent(
          child: NutriInlineAlert(
            title: 'Plan unavailable',
            message: error.toString(),
            variant: NutriBadgeVariant.destructive,
          ),
        ),
        data: (state) => _PlanSummaryContent(state: state),
      ),
    );
  }
}

class _PlanSummaryContent extends ConsumerWidget {
  const _PlanSummaryContent({required this.state});

  final PlanSummaryState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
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
          if (!auth.isAuthenticated) ...[
            NutriInlineAlert(
              title: 'Preview mode',
              message: 'Sign in to save or apply this plan.',
              variant: NutriBadgeVariant.info,
            ),
            const SizedBox(height: NutriPawSpacing.md),
          ],
          NutriPawCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.plan.title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: NutriPawSpacing.sm),
                Wrap(
                  spacing: NutriPawSpacing.sm,
                  runSpacing: NutriPawSpacing.sm,
                  children: [
                    NutriBadge(label: '${state.plan.days.length} days'),
                    NutriBadge(
                      label: state.confirmed ? 'Saved' : 'Pending save',
                      variant: state.confirmed
                          ? NutriBadgeVariant.success
                          : NutriBadgeVariant.warning,
                    ),
                    if (state.plan.petId != null)
                      NutriBadge(label: state.plan.petId!),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          if (state.plan.days.isEmpty)
            EmptyStateCard(
              icon: Icons.fact_check_rounded,
              title: 'No plan result yet',
              message:
                  'Start generation or open a saved plan to see meals here.',
              action: NutriButton(
                icon: Icons.auto_awesome_rounded,
                onPressed: () => context.go('/plan/create'),
                child: const Text('Create plan'),
              ),
            )
          else
            for (final day in state.plan.days) ...[
              _PlanDayCard(day: day),
              const SizedBox(height: NutriPawSpacing.md),
            ],
          NutriButton(
            fullWidth: true,
            size: NutriButtonSize.large,
            icon: Icons.bookmark_added_rounded,
            isLoading: state.isConfirming,
            onPressed: state.confirmed
                ? null
                : () async {
                    await ref
                        .read(
                          planSummaryViewModelProvider(state.planId).notifier,
                        )
                        .confirmPlan();
                    ref.read(planShellStatusProvider.notifier).state =
                        PlanShellStatus.completed;
                    if (context.mounted) {
                      NutriToast.show(
                        context,
                        'Plan saved and ready to apply.',
                        variant: NutriToastVariant.success,
                        id: 'confirm-plan',
                      );
                    }
                  },
            child: Text(state.confirmed ? 'Plan saved' : 'Save plan'),
          ),
        ],
      ),
    );
  }
}

class _PlanDayCard extends StatelessWidget {
  const _PlanDayCard({required this.day});

  final DietPlanDay day;

  @override
  Widget build(BuildContext context) {
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: day.title, subtitle: day.subtitle),
          const SizedBox(height: NutriPawSpacing.sm),
          for (final meal in day.meals) ...[
            NutriListRow(
              title: meal.title,
              subtitle: meal.summary.isEmpty
                  ? mealTypeLabel(meal.type)
                  : meal.summary,
              leading: const Icon(Icons.restaurant_menu_rounded),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showNutriPlanMealDetailSheet(
                context: context,
                meal: NutriPlanMealDetail(
                  title: meal.title,
                  summary: meal.summary,
                  ingredients: meal.ingredients,
                  nutrition: meal.nutrition,
                ),
              ),
            ),
            const SizedBox(height: NutriPawSpacing.sm),
          ],
        ],
      ),
    );
  }
}
