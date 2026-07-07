import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../auth/auth_controller.dart';
import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import 'home_state.dart';
import 'home_view_model.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeViewModelProvider);
    final state = home.valueOrNull;
    return NutriScaffold(
      header: NutriHeader(
        title: 'NutriPaw',
        subtitle: '宠物饮食计划',
        left: state == null ? null : _HomePetHeader(state: state),
        right: NutriIconButton(
          icon: Icons.auto_awesome_rounded,
          tooltip: '智能规划',
          onPressed: () => _requireAuthOrGo(
            context,
            ref,
            target: '/plan/create',
            contextLabel: '登录后继续创建饮食计划。',
          ),
        ),
      ),
      body: home.when(
        loading: () => const PageSkeleton(),
        error: (error, _) => MainTabContent(
          child: NutriInlineAlert(
            title: '首页暂不可用',
            message: error.toString(),
            variant: NutriBadgeVariant.destructive,
          ),
        ),
        data: (state) => _HomeContent(state: state),
      ),
    );
  }
}

class _HomePetHeader extends ConsumerWidget {
  const _HomePetHeader({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = state.selectedPet;
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(NutriPawRadius.lg),
      onTap: () => _openPetTarget(context, ref, state),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                NutriPetAvatar(
                  name: pet?.name ?? '添加宠物',
                  icon: pet == null
                      ? Icons.add_rounded
                      : _petTypeIcon(pet.type),
                  size: 48,
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: pet == null
                          ? NutriPawColors.warning
                          : NutriPawColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.scaffoldBackgroundColor,
                        width: 2,
                      ),
                    ),
                    child: const SizedBox.square(dimension: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(width: NutriPawSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet == null ? '欢迎使用' : '计划用于',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: NutriPawColors.textMutedFor(theme.brightness),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    pet?.name ?? '添加宠物资料',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded),
          ],
        ),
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
          _CalendarPreview(state: state),
          const SizedBox(height: NutriPawSpacing.lg),
          if (pet == null)
            const _NoPetCard()
          else if (!pet.hasPlan)
            _NoPlanCard(pet: pet)
          else ...[
            _NutritionSummaryCard(summary: state.nutritionSummary),
            const SizedBox(height: NutriPawSpacing.lg),
            _MealList(state: state),
            const SizedBox(height: NutriPawSpacing.lg),
            _WeightActions(state: state, pet: pet),
          ],
        ],
      ),
    );
  }
}

class _NoPetCard extends ConsumerWidget {
  const _NoPetCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.pets_rounded,
            size: 42,
            color: NutriPawColors.primary,
          ),
          const SizedBox(height: NutriPawSpacing.md),
          Text(
            '还没有宠物资料',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: NutriPawSpacing.xs),
          const Text('添加宠物后，即可生成专属饮食计划并追踪每日喂养。'),
          const SizedBox(height: NutriPawSpacing.md),
          NutriButton(
            fullWidth: true,
            icon: Icons.add_rounded,
            onPressed: () => _openOnboarding(context, ref),
            child: const Text('立即添加'),
          ),
        ],
      ),
    );
  }
}

class _NoPlanCard extends ConsumerWidget {
  const _NoPlanCard({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: NutriPawColors.primary,
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              Expanded(
                child: Text(
                  '开始智能饮食规划',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          Text('为 ${pet.name} 生成一份贴合年龄、体重和健康状态的专属计划。'),
          const SizedBox(height: NutriPawSpacing.md),
          NutriButton(
            fullWidth: true,
            icon: Icons.auto_awesome_rounded,
            onPressed: () => _requireAuthOrGo(
              context,
              ref,
              target: '/plan/create',
              contextLabel: '登录后继续创建饮食计划。',
            ),
            child: const Text('开启规划'),
          ),
        ],
      ),
    );
  }
}

class _CalendarPreview extends ConsumerWidget {
  const _CalendarPreview({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: '日历',
            subtitle: formatDisplayDate(state.selectedDate),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NutriButton(
                  size: NutriButtonSize.small,
                  variant: NutriButtonVariant.ghost,
                  onPressed: () => context.go('/calendar'),
                  child: const Text('查看'),
                ),
                NutriIconButton(
                  icon: state.isCalendarExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  tooltip: state.isCalendarExpanded ? '收起月历' : '展开月历',
                  onPressed: () => ref
                      .read(homeViewModelProvider.notifier)
                      .toggleCalendarExpanded(),
                ),
              ],
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          _WeekStrip(state: state),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _MonthPreview(state: state),
            crossFadeState: state.isCalendarExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: NutriPawMotion.control,
          ),
        ],
      ),
    );
  }
}

class _WeekStrip extends ConsumerWidget {
  const _WeekStrip({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = List<DateTime>.generate(
      7,
      (index) => _dateOnly(state.logicalToday).add(Duration(days: index - 2)),
    );
    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: NutriPawSpacing.sm),
        itemBuilder: (context, index) {
          final day = days[index];
          return _DayChip(
            date: day,
            selected: isSameDay(day, state.selectedDate),
            hasPlan: state.entryForDate(day)?.hasPlan == true,
            onTap: () =>
                ref.read(homeViewModelProvider.notifier).selectDate(day),
          );
        },
      ),
    );
  }
}

class _MonthPreview extends ConsumerWidget {
  const _MonthPreview({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: NutriPawSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${state.selectedDate.year}年${state.selectedDate.month}月',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              NutriButton(
                size: NutriButtonSize.small,
                variant: NutriButtonVariant.outline,
                onPressed: () =>
                    ref.read(homeViewModelProvider.notifier).selectToday(),
                child: const Text('今'),
              ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          TableCalendar<_HomeMarker>(
            firstDay: DateTime(2020),
            lastDay: DateTime(2035, 12, 31),
            focusedDay: state.selectedDate,
            selectedDayPredicate: (day) => isSameDay(day, state.selectedDate),
            eventLoader: (day) => state.entryForDate(day)?.hasPlan == true
                ? const [_HomeMarker.plan]
                : const [],
            headerVisible: false,
            calendarFormat: CalendarFormat.month,
            availableCalendarFormats: const {CalendarFormat.month: '月'},
            startingDayOfWeek: StartingDayOfWeek.monday,
            daysOfWeekHeight: 26,
            rowHeight: 40,
            calendarStyle: CalendarStyle(
              outsideDaysVisible: false,
              todayDecoration: BoxDecoration(
                color: NutriPawColors.secondary.withValues(alpha: 0.24),
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: NutriPawColors.primary,
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(color: Colors.transparent),
              markerSize: 0,
            ),
            calendarBuilders: CalendarBuilders<_HomeMarker>(
              dowBuilder: (context, day) => Center(
                child: Text(
                  _weekday(day),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: NutriPawColors.textMutedFor(
                      Theme.of(context).brightness,
                    ),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              markerBuilder: (context, day, markers) {
                if (markers.isEmpty) {
                  return const SizedBox.shrink();
                }
                return const Positioned(
                  bottom: 4,
                  child: _MarkerDot(color: NutriPawColors.primary),
                );
              },
            ),
            onDaySelected: (selectedDay, _) {
              ref.read(homeViewModelProvider.notifier).selectDate(selectedDay);
            },
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          const Wrap(
            spacing: NutriPawSpacing.md,
            runSpacing: NutriPawSpacing.sm,
            children: [
              _LegendItem(color: NutriPawColors.primary, label: '饮食计划'),
              _LegendItem(color: NutriPawColors.secondary, label: '今天'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.date,
    required this.selected,
    required this.hasPlan,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool hasPlan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NutriPawRadius.lg),
      child: Ink(
        width: 62,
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
            Text(_weekday(date), style: theme.textTheme.labelSmall),
            const SizedBox(height: 4),
            Text(
              '${date.day}',
              style: theme.textTheme.titleLarge?.copyWith(
                color: selected ? Colors.white : null,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 3),
            _MarkerDot(
              color: hasPlan ? NutriPawColors.primary : Colors.transparent,
            ),
          ],
        ),
      ),
    );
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
          const SectionHeader(title: '营养进度', subtitle: '今日计划完成情况'),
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
                    _MacroRow(label: '蛋白质', macro: summary.protein),
                    _MacroRow(label: '脂肪', macro: summary.fat),
                    _MacroRow(label: '碳水', macro: summary.carbs),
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
      return EmptyStateCard(
        icon: Icons.restaurant_rounded,
        title: '当天暂无餐食',
        message: '换个日期查看，或前往智能规划生成新的饮食计划。',
        action: NutriButton(
          icon: Icons.auto_awesome_rounded,
          onPressed: () => _requireAuthOrGo(
            context,
            ref,
            target: '/plan/create',
            contextLabel: '登录后继续创建饮食计划。',
          ),
          child: const Text('开启规划'),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SectionHeader(
                title: '今日餐食',
                subtitle: formatDisplayDate(state.selectedDate),
              ),
            ),
            if (state.selectedDateIsFuture)
              const NutriBadge(label: '仅查看', variant: NutriBadgeVariant.info),
          ],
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
            onToggleComplete: state.selectedDateIsFuture
                ? null
                : (value) => _toggleMeal(context, ref, meal.id, value),
            onTap: () => showNutriPlanMealDetailSheet(
              context: context,
              meal: NutriPlanMealDetail(
                title: meal.name,
                summary: meal.description ?? meal.aiTip ?? '餐食详情',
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

  Future<void> _toggleMeal(
    BuildContext context,
    WidgetRef ref,
    String mealId,
    bool value,
  ) async {
    await ref.read(homeViewModelProvider.notifier).toggleMeal(mealId, value);
    if (context.mounted) {
      NutriToast.show(
        context,
        value ? '餐食已完成。' : '餐食已重新打开。',
        variant: NutriToastVariant.success,
        id: 'home-meal-$mealId',
      );
    }
  }
}

class _WeightActions extends ConsumerWidget {
  const _WeightActions({required this.state, required this.pet});

  final HomeState state;
  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latest = state.latestWeight;
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(title: '体重与行动', subtitle: '记录变化，查看趋势'),
          const SizedBox(height: NutriPawSpacing.md),
          Row(
            children: [
              Expanded(
                child: NutriMetricCard(
                  label: '最近体重',
                  value: latest == null
                      ? '-- kg'
                      : '${latest.weight.toStringAsFixed(1)} kg',
                  subtitle: latest?.recordedDate ?? '暂无记录',
                  icon: Icons.monitor_weight_rounded,
                ),
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              Expanded(
                child: NutriMetricCard(
                  label: '餐食完成',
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
          Row(
            children: [
              Expanded(
                child: NutriButton(
                  variant: NutriButtonVariant.outline,
                  icon: Icons.show_chart_rounded,
                  onPressed: () => _requireAuthOrGo(
                    context,
                    ref,
                    target: '/pet/${Uri.encodeComponent(pet.id)}/weight',
                    contextLabel: '登录后查看体重趋势。',
                  ),
                  child: const Text('体重趋势'),
                ),
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              Expanded(
                child: NutriButton(
                  icon: Icons.add_chart_rounded,
                  onPressed: () => _recordWeight(context, ref, state),
                  child: const Text('记录体重'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MarkerDot(color: color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _MarkerDot extends StatelessWidget {
  const _MarkerDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: const SizedBox.square(dimension: 6),
    );
  }
}

enum _HomeMarker { plan }

Future<void> _openPetTarget(
  BuildContext context,
  WidgetRef ref,
  HomeState state,
) async {
  final auth = ref.read(authControllerProvider);
  if (!auth.isAuthenticated) {
    ref
        .read(authControllerProvider.notifier)
        .promptAuth(target: '/profile', contextLabel: '登录后管理宠物资料。');
    return;
  }
  if (state.pets.isEmpty) {
    context.go('/onboarding/step1?from=${Uri.encodeComponent('/')}');
    return;
  }
  final selected = await showNutriPetSelectorSheet(
    context: context,
    pets: [
      for (final pet in state.pets)
        NutriPetOption(
          id: pet.id,
          name: pet.name,
          subtitle: pet.subtitle,
          speciesIcon: _petTypeIcon(pet.type),
        ),
    ],
    selectedPetId: state.selectedPetId,
  );
  if (selected != null) {
    await ref.read(homeViewModelProvider.notifier).selectPet(selected);
  }
}

void _openOnboarding(BuildContext context, WidgetRef ref) {
  _requireAuthOrGo(
    context,
    ref,
    target: '/onboarding/step1?from=${Uri.encodeComponent('/')}',
    contextLabel: '登录后添加宠物资料。',
  );
}

void _requireAuthOrGo(
  BuildContext context,
  WidgetRef ref, {
  required String target,
  required String contextLabel,
}) {
  final auth = ref.read(authControllerProvider);
  if (!auth.isAuthenticated) {
    ref
        .read(authControllerProvider.notifier)
        .promptAuth(target: target, contextLabel: contextLabel);
    return;
  }
  context.go(target);
}

Future<void> _recordWeight(
  BuildContext context,
  WidgetRef ref,
  HomeState state,
) async {
  final pet = state.selectedPet;
  if (pet == null) {
    _openOnboarding(context, ref);
    return;
  }
  final data = await showNutriWeightRecordSheet(
    context: context,
    initialValue: state.latestWeight == null
        ? NutriWeightRecordData(weightKg: pet.weight, date: state.logicalToday)
        : NutriWeightRecordData(
            weightKg: state.latestWeight!.weight,
            date:
                DateTime.tryParse(state.latestWeight!.recordedDate) ??
                state.logicalToday,
            note: state.latestWeight!.notes,
          ),
    petName: pet.name,
    petSubtitle: pet.breed ?? pet.typeLabel,
  );
  if (data == null) {
    return;
  }
  await ref
      .read(homeViewModelProvider.notifier)
      .recordWeight(weight: data.weightKg, date: data.date, notes: data.note);
  if (context.mounted) {
    NutriToast.show(
      context,
      '体重记录已保存。',
      variant: NutriToastVariant.success,
      id: 'home-weight',
    );
  }
}

IconData _petTypeIcon(String type) {
  return type == 'cat' ? Icons.pets_rounded : Icons.cruelty_free_rounded;
}

DateTime _dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

String _weekday(DateTime value) {
  const labels = ['一', '二', '三', '四', '五', '六', '日'];
  return '周${labels[value.weekday - 1]}';
}
