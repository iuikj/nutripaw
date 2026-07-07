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
    final state = summary.valueOrNull;
    return NutriScaffold(
      header: NutriHeader(
        title: '专属计划',
        subtitle: state?.hasResult == true ? state!.petSubtitle : null,
        onBack: () => context.go('/'),
        right: state?.hasResult == true
            ? NutriIconButton(
                icon: Icons.add_rounded,
                tooltip: '重新规划',
                onPressed: () => _retryCreate(context, ref, state),
              )
            : null,
      ),
      body: summary.when(
        loading: () => const MainTabContent(
          child: NutriPawCard(
            child: Column(
              children: [
                NutriLoadingSpinner(),
                SizedBox(height: NutriPawSpacing.md),
                Text('正在载入计划...'),
              ],
            ),
          ),
        ),
        error: (error, _) => MainTabContent(
          child: NutriInlineAlert(
            title: '计划暂不可用',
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
    if (!state.hasResult) {
      return const MainTabContent(child: _EmptyPlanState());
    }

    return MainTabContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.errorMessage != null) ...[
            NutriInlineAlert(
              message: state.errorMessage!,
              variant: state.locallyApplied
                  ? NutriBadgeVariant.info
                  : NutriBadgeVariant.warning,
            ),
            const SizedBox(height: NutriPawSpacing.md),
          ],
          if (!auth.isAuthenticated) ...[
            const NutriInlineAlert(
              title: '预览模式',
              message: '登录后可以保存并应用这份计划。',
              variant: NutriBadgeVariant.info,
            ),
            const SizedBox(height: NutriPawSpacing.md),
          ],
          _PlanHeroCard(state: state),
          const SizedBox(height: NutriPawSpacing.lg),
          _WeekSelector(state: state),
          const SizedBox(height: NutriPawSpacing.lg),
          _NutritionOverview(state: state),
          const SizedBox(height: NutriPawSpacing.lg),
          _GuidanceSections(state: state),
          const SizedBox(height: NutriPawSpacing.lg),
          _MealTimeline(state: state),
          const SizedBox(height: NutriPawSpacing.lg),
          _ActionArea(state: state),
        ],
      ),
    );
  }
}

class _PlanHeroCard extends StatelessWidget {
  const _PlanHeroCard({required this.state});

  final PlanSummaryState state;

  @override
  Widget build(BuildContext context) {
    return NutriPawCard(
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
              NutriBadge(label: '${state.plan.days.length} 天计划'),
              NutriBadge(
                label: state.confirmed
                    ? (state.locallyApplied ? '已本地应用' : '已保存')
                    : '待保存',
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
    );
  }
}

class _EmptyPlanState extends ConsumerWidget {
  const _EmptyPlanState();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.62,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(
              dimension: 78,
              child: Icon(
                Icons.restaurant_menu_rounded,
                color: theme.colorScheme.primary,
                size: 32,
              ),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.xl),
          Text(
            '暂无计划数据',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          Text(
            '还没有生成过饮食计划，快为您的爱宠创建一个专属计划吧！',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: NutriPawColors.textMutedFor(theme.brightness),
              height: 1.5,
            ),
          ),
          const SizedBox(height: NutriPawSpacing.xl),
          SizedBox(
            width: 160,
            child: NutriButton(
              icon: Icons.add_rounded,
              onPressed: () => _retryCreate(context, ref, null),
              child: const Text('创建计划'),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekSelector extends ConsumerWidget {
  const _WeekSelector({required this.state});

  final PlanSummaryState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: '周计划', subtitle: '选择查看每天餐食安排'),
        const SizedBox(height: NutriPawSpacing.sm),
        SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.plan.days.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: NutriPawSpacing.sm),
            itemBuilder: (context, index) {
              final day = state.plan.days[index];
              final selected = index == state.activeWeekIndex;
              return InkWell(
                onTap: () => ref
                    .read(planSummaryViewModelProvider(state.planId).notifier)
                    .selectWeek(index),
                borderRadius: BorderRadius.circular(NutriPawRadius.lg),
                child: Ink(
                  width: 132,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(NutriPawRadius.lg),
                    border: Border.all(
                      color: NutriPawColors.borderFor(
                        Theme.of(context).brightness,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '第 ${index + 1} 天',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: selected ? Colors.white : null,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        day.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: selected ? Colors.white : null,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _NutritionOverview extends StatelessWidget {
  const _NutritionOverview({required this.state});

  final PlanSummaryState state;

  @override
  Widget build(BuildContext context) {
    final nutrition = state.activeNutrition;
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(title: '营养概览', subtitle: '当前日期的餐食比例'),
          const SizedBox(height: NutriPawSpacing.md),
          if (nutrition.isEmpty)
            const Text('当前计划没有可展示的营养数据。')
          else
            for (final entry in nutrition.entries.take(4)) ...[
              Row(
                children: [
                  SizedBox(width: 88, child: Text(_macroLabel(entry.key))),
                  Expanded(child: NutriProgressBar(value: entry.value)),
                  const SizedBox(width: NutriPawSpacing.sm),
                  Text('${(entry.value * 100).round()}%'),
                ],
              ),
              const SizedBox(height: NutriPawSpacing.sm),
            ],
        ],
      ),
    );
  }
}

class _GuidanceSections extends ConsumerWidget {
  const _GuidanceSections({required this.state});

  final PlanSummaryState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(
      planSummaryViewModelProvider(state.planId).notifier,
    );
    return Column(
      children: [
        NutriDisclosure(
          title: '规划原则',
          subtitle: '理解这份计划的营养逻辑',
          leading: const Icon(Icons.psychology_rounded),
          initiallyExpanded: state.expandedPrinciples,
          onExpansionChanged: (_) => notifier.togglePrinciples(),
          child: _BulletList(items: state.principles),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        NutriDisclosure(
          title: '喂养建议',
          subtitle: '执行计划时需要观察的细节',
          leading: const Icon(Icons.tips_and_updates_rounded),
          initiallyExpanded: state.expandedSuggestions,
          onExpansionChanged: (_) => notifier.toggleSuggestions(),
          child: _BulletList(items: state.suggestions),
        ),
      ],
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Icon(
                  Icons.circle,
                  size: 6,
                  color: NutriPawColors.primary,
                ),
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              Expanded(child: Text(item)),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.sm),
        ],
      ],
    );
  }
}

class _MealTimeline extends StatelessWidget {
  const _MealTimeline({required this.state});

  final PlanSummaryState state;

  @override
  Widget build(BuildContext context) {
    final day = state.activeDay;
    final meals = day?.meals ?? const <DietPlanMeal>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: '餐食安排',
          subtitle: day?.subtitle ?? day?.title ?? '当前日期',
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        if (meals.isEmpty)
          const EmptyStateCard(
            icon: Icons.restaurant_menu_rounded,
            title: '当天暂无餐食',
            message: '选择其他日期，或重新生成计划。',
          )
        else
          for (var index = 0; index < meals.length; index++) ...[
            _MealTimelineRow(meal: meals[index], index: index),
            const SizedBox(height: NutriPawSpacing.sm),
          ],
      ],
    );
  }
}

class _MealTimelineRow extends StatelessWidget {
  const _MealTimelineRow({required this.meal, required this.index});

  final DietPlanMeal meal;
  final int index;

  @override
  Widget build(BuildContext context) {
    return NutriListRow(
      title: meal.title,
      subtitle: meal.summary.isEmpty ? mealTypeLabel(meal.type) : meal.summary,
      leading: CircleAvatar(
        backgroundColor: NutriPawColors.secondary.withValues(alpha: 0.34),
        child: Text('${index + 1}'),
      ),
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
    );
  }
}

class _ActionArea extends ConsumerWidget {
  const _ActionArea({required this.state});

  final PlanSummaryState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NutriButton(
          key: const Key('plan-summary-save-apply'),
          fullWidth: true,
          size: NutriButtonSize.large,
          icon: Icons.bookmark_added_rounded,
          isLoading: state.isConfirming,
          onPressed: state.confirmed
              ? null
              : () async {
                  await ref
                      .read(planSummaryViewModelProvider(state.planId).notifier)
                      .confirmPlan();
                  ref.read(planShellStatusProvider.notifier).state =
                      PlanShellStatus.completed;
                  if (!context.mounted) {
                    return;
                  }
                  final next = ref
                      .read(planSummaryViewModelProvider(state.planId))
                      .valueOrNull;
                  NutriToast.show(
                    context,
                    next?.locallyApplied == true ? '计划已在本地应用。' : '计划已保存并应用。',
                    variant: next?.locallyApplied == true
                        ? NutriToastVariant.info
                        : NutriToastVariant.success,
                    id: 'confirm-plan',
                  );
                },
          child: Text(state.confirmed ? '计划已保存' : '保存并应用'),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        NutriButton(
          key: const Key('plan-summary-retry-create'),
          fullWidth: true,
          variant: NutriButtonVariant.ghost,
          icon: Icons.refresh_rounded,
          onPressed: () => _retryCreate(context, ref, state),
          child: const Text('重新规划'),
        ),
      ],
    );
  }
}

void _retryCreate(
  BuildContext context,
  WidgetRef ref,
  PlanSummaryState? state,
) {
  final router = GoRouter.of(context);
  if (state != null) {
    ref.read(planSummaryViewModelProvider(state.planId).notifier).retryCreate();
  }
  router.go('/plan/create');
}

String _macroLabel(String value) {
  final normalized = value.toLowerCase();
  if (normalized.contains('protein')) {
    return '蛋白质';
  }
  if (normalized.contains('fat')) {
    return '脂肪';
  }
  if (normalized.contains('carb')) {
    return '碳水';
  }
  if (normalized.contains('fiber')) {
    return '纤维';
  }
  return value;
}
