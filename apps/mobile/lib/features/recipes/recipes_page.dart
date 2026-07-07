import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import 'recipes_state.dart';
import 'recipes_view_model.dart';

const _scopeOptions = [('all', '全部'), ('system', '系统'), ('custom', '我的')];

const _macroFields = [
  _NutrientField('calories', '热量', 'kcal'),
  _NutrientField('protein', '蛋白质', 'g'),
  _NutrientField('fat', '脂肪', 'g'),
  _NutrientField('carbohydrates', '碳水', 'g'),
  _NutrientField('dietaryFiber', '膳食纤维', 'g'),
  _NutrientField('water', '水分', 'g'),
];

const _mineralFields = [
  _NutrientField('calcium', '钙', 'mg'),
  _NutrientField('phosphorus', '磷', 'mg'),
  _NutrientField('iron', '铁', 'mg'),
  _NutrientField('zinc', '锌', 'mg'),
  _NutrientField('sodium', '钠', 'mg'),
  _NutrientField('potassium', '钾', 'mg'),
  _NutrientField('magnesium', '镁', 'mg'),
  _NutrientField('copper', '铜', 'mg'),
  _NutrientField('manganese', '锰', 'mg'),
  _NutrientField('iodine', '碘', 'ug'),
  _NutrientField('selenium', '硒', 'ug'),
];

const _vitaminFields = [
  _NutrientField('vitaminA', '维生素 A', 'IU'),
  _NutrientField('vitaminD', '维生素 D', 'IU'),
  _NutrientField('vitaminE', '维生素 E', 'mg'),
  _NutrientField('vitaminB1', '维生素 B1', 'mg'),
];

const _fattyFields = [
  _NutrientField('epa', 'EPA', 'mg'),
  _NutrientField('dha', 'DHA', 'mg'),
  _NutrientField('epaDha', 'EPA+DHA', 'mg'),
];

const _otherFields = [
  _NutrientField('choline', '胆碱', 'mg'),
  _NutrientField('taurine', '牛磺酸', 'mg'),
  _NutrientField('cholesterol', '胆固醇', 'mg'),
  _NutrientField('boneContent', '骨骼含量', '%'),
];

class RecipesPage extends ConsumerWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesViewModelProvider);
    return NutriScaffold(
      scrollable: false,
      padding: EdgeInsets.zero,
      header: recipes.maybeWhen(
        data: (state) => _RecipesHeader(state: state),
        orElse: () => const _RecipesHeader(),
      ),
      body: recipes.when(
        loading: () =>
            const Padding(padding: EdgeInsets.all(20), child: PageSkeleton()),
        error: (error, _) => MainTabContent(
          child: NutriInlineAlert(
            title: '食谱与食材不可用',
            message: error.toString(),
            variant: NutriBadgeVariant.destructive,
          ),
        ),
        data: (state) => _RecipesContent(state: state),
      ),
    );
  }
}

class _RecipesHeader extends ConsumerWidget {
  const _RecipesHeader({this.state});

  final RecipesState? state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final top = MediaQuery.paddingOf(context).top + 12;
    final activeTab = state?.activeTab ?? RecipesTab.plans;

    return DecoratedBox(
      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, top, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(NutriPawRadius.pill),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      Icons.restaurant_menu_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: NutriPawSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '食谱与食材',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '管理饮食计划与食材库',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: NutriPawColors.textMutedFor(theme.brightness),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: NutriPawSpacing.md),
            _PillTabs(
              activeTab: activeTab,
              onChanged: state == null
                  ? null
                  : (tab) => ref
                        .read(recipesViewModelProvider.notifier)
                        .setActiveTab(tab),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillTabs extends StatelessWidget {
  const _PillTabs({required this.activeTab, this.onChanged});

  final RecipesTab activeTab;
  final ValueChanged<RecipesTab>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(NutriPawRadius.lg),
        border: Border.all(color: NutriPawColors.borderFor(theme.brightness)),
        boxShadow: NutriPawShadows.soft(context),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Expanded(
              child: _PillTabButton(
                label: '食谱',
                icon: Icons.menu_book_rounded,
                selected: activeTab == RecipesTab.plans,
                onTap: onChanged == null
                    ? null
                    : () => onChanged!(RecipesTab.plans),
              ),
            ),
            Expanded(
              child: _PillTabButton(
                label: '食材库',
                icon: Icons.inventory_2_rounded,
                selected: activeTab == RecipesTab.ingredients,
                onTap: onChanged == null
                    ? null
                    : () => onChanged!(RecipesTab.ingredients),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillTabButton extends StatelessWidget {
  const _PillTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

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
        borderRadius: BorderRadius.circular(NutriPawRadius.md),
        child: AnimatedContainer(
          duration: NutriPawMotion.control,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(NutriPawRadius.md),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: NutriPawSpacing.xs),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipesContent extends StatelessWidget {
  const _RecipesContent({required this.state});

  final RecipesState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: NutriPawMotion.sheet,
      child: state.activeTab == RecipesTab.plans
          ? _PlansTab(key: const ValueKey('plans'), state: state)
          : _IngredientsTab(key: const ValueKey('ingredients'), state: state),
    );
  }
}

class _PlansTab extends ConsumerWidget {
  const _PlansTab({required this.state, super.key});

  final RecipesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.plans.isEmpty) {
      return MainTabContent(
        child: EmptyStateCard(
          icon: Icons.restaurant_menu_rounded,
          title: '暂无保存的食谱',
          message: '为您的爱宠生成一份饮食计划后，即可在这里管理',
          action: NutriButton(
            icon: Icons.add_rounded,
            onPressed: () => context.go('/plan/create'),
            child: const Text('去创建'),
          ),
        ),
      );
    }

    final groups = state.plansByPet.entries.toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (state.errorMessage != null) ...[
          NutriInlineAlert(
            message: state.errorMessage!,
            variant: NutriBadgeVariant.warning,
          ),
          const SizedBox(height: NutriPawSpacing.md),
        ],
        for (final group in groups) ...[
          _PetPlanGroupHeader(
            petId: group.key,
            pet: state.petById(group.key),
            count: group.value.length,
            collapsed: state.isPetGroupCollapsed(group.key),
            onTap: () => ref
                .read(recipesViewModelProvider.notifier)
                .togglePetGroup(group.key),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [
                for (final plan in group.value) ...[
                  _PlanCard(plan: plan, state: state),
                  const SizedBox(height: NutriPawSpacing.md),
                ],
              ],
            ),
            crossFadeState: state.isPetGroupCollapsed(group.key)
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: NutriPawMotion.sheet,
          ),
          const SizedBox(height: NutriPawSpacing.sm),
        ],
      ],
    );
  }
}

class _PetPlanGroupHeader extends StatelessWidget {
  const _PetPlanGroupHeader({
    required this.petId,
    required this.count,
    required this.collapsed,
    required this.onTap,
    this.pet,
  });

  final String petId;
  final Pet? pet;
  final int count;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final petName = pet?.name ?? (petId == '_unknown' ? '未关联宠物' : '宠物');
    return Padding(
      padding: const EdgeInsets.only(bottom: NutriPawSpacing.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NutriPawRadius.lg),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.12,
                ),
                child: Text(
                  petName.characters.first.toUpperCase(),
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: NutriPawSpacing.md),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: NutriPawColors.textMainFor(theme.brightness),
                      fontWeight: FontWeight.w900,
                    ),
                    children: [
                      TextSpan(text: petName),
                      TextSpan(
                        text: '  $count 个食谱',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: NutriPawColors.textMutedFor(theme.brightness),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedRotation(
                turns: collapsed ? -0.25 : 0,
                duration: NutriPawMotion.control,
                child: Icon(
                  Icons.expand_more_rounded,
                  color: NutriPawColors.textMutedFor(theme.brightness),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard({required this.plan, required this.state});

  final DietPlanSummary plan;
  final RecipesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final pet = state.petById(plan.petId);
    final petName = pet?.name ?? '宠物';
    final isApplying = state.applyingPlanId == plan.id;
    final isDeleting = state.deletingPlanId == plan.id;

    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PetTypeIcon(type: plan.petType),
              const SizedBox(width: NutriPawSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$petName 的食谱',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (plan.petBreed?.isNotEmpty == true) plan.petBreed!,
                        if (plan.petWeight > 0)
                          '${plan.petWeight.toStringAsFixed(1)}kg',
                        _formatDate(plan.createdAt),
                      ].where((item) => item.isNotEmpty).join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: NutriPawColors.textMutedFor(theme.brightness),
                      ),
                    ),
                  ],
                ),
              ),
              if (plan.isActive)
                const NutriBadge(
                  label: '使用中',
                  variant: NutriBadgeVariant.success,
                ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.md),
          Wrap(
            spacing: NutriPawSpacing.md,
            runSpacing: NutriPawSpacing.xs,
            children: [
              _MetaChip(icon: Icons.calendar_month_rounded, label: '4 周计划'),
              if (plan.isActive && plan.appliedAt != null)
                _MetaChip(
                  icon: Icons.schedule_rounded,
                  label: '${_formatDate(plan.appliedAt)} 应用',
                ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.md),
          Row(
            children: [
              if (!plan.isActive) ...[
                Expanded(
                  child: NutriButton(
                    icon: isApplying
                        ? Icons.sync_rounded
                        : Icons.play_arrow_rounded,
                    isLoading: isApplying,
                    onPressed: state.applyingPlanId != null
                        ? null
                        : () => _applyPlan(context, ref, petName),
                    child: Text(isApplying ? '应用中' : '应用'),
                  ),
                ),
                const SizedBox(width: NutriPawSpacing.sm),
              ],
              Expanded(
                child: NutriButton(
                  variant: NutriButtonVariant.outline,
                  icon: Icons.visibility_rounded,
                  onPressed: () => context.go(
                    '/plan/summary?planId=${Uri.encodeComponent(plan.id)}',
                  ),
                  child: const Text('查看'),
                ),
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              NutriButton(
                variant: NutriButtonVariant.destructive,
                icon: Icons.delete_outline_rounded,
                isLoading: isDeleting,
                onPressed: isDeleting ? null : () => _deletePlan(context, ref),
                child: const Text('删除'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _applyPlan(
    BuildContext context,
    WidgetRef ref,
    String petName,
  ) async {
    final result = await ref
        .read(recipesViewModelProvider.notifier)
        .applyPlan(plan.id);
    if (!context.mounted) {
      return;
    }
    NutriToast.show(
      context,
      result.success
          ? '已应用「$petName」的食谱，已生成${result.mealsCreated ?? 0}天餐食'
          : result.message,
      variant: result.success
          ? NutriToastVariant.success
          : NutriToastVariant.error,
      id: 'apply-plan',
    );
  }

  Future<void> _deletePlan(BuildContext context, WidgetRef ref) async {
    final confirmed = await showNutriConfirmDialog(
      context: context,
      title: '确认删除食谱？',
      message: '删除后将无法恢复，确定要继续吗？',
      confirmLabel: '确认删除',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    final result = await ref
        .read(recipesViewModelProvider.notifier)
        .deletePlan(plan.id);
    if (!context.mounted) {
      return;
    }
    NutriToast.show(
      context,
      result.message,
      variant: result.success
          ? NutriToastVariant.success
          : NutriToastVariant.error,
      id: 'delete-plan',
    );
  }
}

class _IngredientsTab extends ConsumerStatefulWidget {
  const _IngredientsTab({required this.state, super.key});

  final RecipesState state;

  @override
  ConsumerState<_IngredientsTab> createState() => _IngredientsTabState();
}

class _IngredientsTabState extends ConsumerState<_IngredientsTab> {
  late final TextEditingController _search = TextEditingController(
    text: widget.state.keyword,
  );

  @override
  void didUpdateWidget(covariant _IngredientsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.keyword != _search.text) {
      _search.value = TextEditingValue(
        text: widget.state.keyword,
        selection: TextSelection.collapsed(offset: widget.state.keyword.length),
      );
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _PinnedHeaderDelegate(
            height: 176,
            child: _IngredientFilterBlock(
              state: state,
              search: _search,
              onSearchChanged: (value) => unawaited(
                ref.read(recipesViewModelProvider.notifier).setKeyword(value),
              ),
              onClearSearch: () {
                _search.clear();
                unawaited(
                  ref.read(recipesViewModelProvider.notifier).setKeyword(''),
                );
              },
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '共 ${state.ingredientTotal} 种食材',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: NutriPawColors.textMutedFor(
                          Theme.of(context).brightness,
                        ),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _openIngredientSheet(context),
                    icon: const Icon(Icons.add_circle_rounded, size: 18),
                    label: const Text('新增自定义'),
                  ),
                ],
              ),
              const SizedBox(height: NutriPawSpacing.sm),
              if (state.isLoadingIngredients && state.ingredients.isEmpty)
                const _IngredientSkeletons()
              else if (state.ingredients.isEmpty)
                EmptyStateCard(
                  icon: Icons.inventory_2_rounded,
                  title: state.keyword.isEmpty ? '暂无食材' : '未找到匹配的食材',
                  message: state.keyword.isEmpty
                      ? '添加一个自定义食材，或稍后重试同步食材库。'
                      : '清除搜索或切换分类后再试。',
                  action: NutriButton(
                    icon: Icons.add_rounded,
                    onPressed: () => _openIngredientSheet(context),
                    child: const Text('添加自定义食材'),
                  ),
                )
              else ...[
                for (final ingredient in state.ingredients) ...[
                  _IngredientLibraryCard(
                    ingredient: ingredient,
                    deleting: state.deletingIngredientId == ingredient.id,
                    onEdit: ingredient.isSystem
                        ? null
                        : () => _openIngredientSheet(
                            context,
                            ingredient: ingredient,
                          ),
                    onDelete: ingredient.isSystem
                        ? null
                        : () => _deleteIngredient(context, ingredient),
                  ),
                  const SizedBox(height: NutriPawSpacing.md),
                ],
                if (state.hasMoreIngredients)
                  NutriButton(
                    variant: NutriButtonVariant.outline,
                    icon: Icons.expand_more_rounded,
                    isLoading: state.isLoadingMoreIngredients,
                    onPressed: state.isLoadingMoreIngredients
                        ? null
                        : () => ref
                              .read(recipesViewModelProvider.notifier)
                              .loadMoreIngredients(),
                    child: Text(
                      state.isLoadingMoreIngredients ? '加载中' : '加载更多',
                    ),
                  ),
              ],
            ]),
          ),
        ),
      ],
    );
  }

  Future<void> _openIngredientSheet(
    BuildContext context, {
    Ingredient? ingredient,
  }) async {
    final formKey = GlobalKey<_IngredientFormState>();
    final draft = await showNutriSheet<IngredientDraft>(
      context: context,
      title: ingredient == null ? '添加自定义食材' : '编辑自定义食材',
      subtitle: '所有营养数值按每 100 g 可食部分填写',
      draggable: true,
      maxHeightFactor: 0.92,
      actions: [
        const NutriSheetCloseButton(label: '取消'),
        NutriButton(
          onPressed: () => formKey.currentState?._submit(),
          child: Text(ingredient == null ? '创建食材' : '保存修改'),
        ),
      ],
      builder: (context) => _IngredientForm(
        key: formKey,
        initial: ingredient,
        categories: widget.state.categoryItems,
      ),
    );
    if (draft == null) {
      return;
    }
    final result = await ref
        .read(recipesViewModelProvider.notifier)
        .saveIngredient(ingredientId: ingredient?.id, draft: draft);
    if (!context.mounted) {
      return;
    }
    NutriToast.show(
      context,
      result.message,
      variant: result.success
          ? NutriToastVariant.success
          : NutriToastVariant.error,
      id: 'ingredient-save',
    );
  }

  Future<void> _deleteIngredient(
    BuildContext context,
    Ingredient ingredient,
  ) async {
    final confirmed = await showNutriConfirmDialog(
      context: context,
      title: '删除该食材？',
      message: '将从您的自定义食材中移除「${ingredient.name}」',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    final result = await ref
        .read(recipesViewModelProvider.notifier)
        .deleteIngredient(ingredient.id);
    if (!context.mounted) {
      return;
    }
    NutriToast.show(
      context,
      result.message,
      variant: result.success
          ? NutriToastVariant.success
          : NutriToastVariant.error,
      id: 'delete-ingredient',
    );
  }
}

class _IngredientFilterBlock extends ConsumerWidget {
  const _IngredientFilterBlock({
    required this.state,
    required this.search,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  final RecipesState state;
  final TextEditingController search;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor.withValues(alpha: 0.96),
        border: Border(
          bottom: BorderSide(color: NutriPawColors.borderFor(theme.brightness)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: Column(
          children: [
            NutriTextField(
              controller: search,
              hintText: '搜索食材名称',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: state.keyword.isEmpty
                  ? null
                  : IconButton(
                      tooltip: '清除搜索',
                      onPressed: onClearSearch,
                      icon: const Icon(Icons.close_rounded),
                    ),
              onChanged: onSearchChanged,
            ),
            const SizedBox(height: NutriPawSpacing.sm),
            _ScopeSegmentedControl(state: state),
            const SizedBox(height: NutriPawSpacing.sm),
            SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _CategoryChip(
                    label: '全部分类',
                    selected: state.selectedCategory == null,
                    onTap: () => ref
                        .read(recipesViewModelProvider.notifier)
                        .setCategory(null),
                  ),
                  for (final category in state.categories) ...[
                    const SizedBox(width: NutriPawSpacing.xs),
                    _CategoryChip(
                      label: category,
                      selected: state.selectedCategory == category,
                      onTap: () => ref
                          .read(recipesViewModelProvider.notifier)
                          .setCategory(
                            state.selectedCategory == category
                                ? null
                                : category,
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScopeSegmentedControl extends ConsumerWidget {
  const _ScopeSegmentedControl({required this.state});

  final RecipesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(NutriPawRadius.md),
        border: Border.all(color: NutriPawColors.borderFor(theme.brightness)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (final option in _scopeOptions)
              Expanded(
                child: _SmallSegmentButton(
                  label: option.$2,
                  selected: state.scope == option.$1,
                  onTap: () => ref
                      .read(recipesViewModelProvider.notifier)
                      .setScope(option.$1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SmallSegmentButton extends StatelessWidget {
  const _SmallSegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NutriPawRadius.sm),
      child: AnimatedContainer(
        duration: NutriPawMotion.control,
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(NutriPawRadius.sm),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected
                ? NutriPawColors.textMainLight
                : NutriPawColors.textMutedFor(theme.brightness),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ActionChip(
      onPressed: onTap,
      label: Text(label),
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: selected
            ? NutriPawColors.textMainLight
            : NutriPawColors.textMutedFor(theme.brightness),
        fontWeight: FontWeight.w900,
      ),
      backgroundColor: selected ? theme.colorScheme.primary : theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NutriPawRadius.pill),
        side: BorderSide(color: NutriPawColors.borderFor(theme.brightness)),
      ),
    );
  }
}

class _IngredientLibraryCard extends StatelessWidget {
  const _IngredientLibraryCard({
    required this.ingredient,
    required this.deleting,
    this.onEdit,
    this.onDelete,
  });

  final Ingredient ingredient;
  final bool deleting;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCustom = !ingredient.isSystem;
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _IngredientAvatar(ingredient: ingredient, size: 44),
              const SizedBox(width: NutriPawSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            ingredient.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        NutriBadge(
                          label: isCustom ? '自定义' : '系统',
                          variant: isCustom
                              ? NutriBadgeVariant.success
                              : NutriBadgeVariant.neutral,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        ingredient.category,
                        ingredient.subCategory,
                        if (ingredient.note?.isNotEmpty == true)
                          ingredient.note!,
                      ].where((item) => item.isNotEmpty).join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: NutriPawColors.textMutedFor(theme.brightness),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.md),
          Row(
            children: [
              Expanded(
                child: _NutrientCell(
                  label: '热量',
                  value: _fmt(ingredient.calories, 'kcal'),
                ),
              ),
              Expanded(
                child: _NutrientCell(
                  label: '蛋白',
                  value: _fmt(ingredient.protein, 'g'),
                ),
              ),
              Expanded(
                child: _NutrientCell(
                  label: '脂肪',
                  value: _fmt(ingredient.fat, 'g'),
                ),
              ),
              Expanded(
                child: _NutrientCell(
                  label: '碳水',
                  value: _fmt(ingredient.carbohydrates, 'g'),
                ),
              ),
            ],
          ),
          if (isCustom) ...[
            const SizedBox(height: NutriPawSpacing.md),
            Row(
              children: [
                Expanded(
                  child: NutriButton(
                    variant: NutriButtonVariant.outline,
                    size: NutriButtonSize.small,
                    icon: Icons.edit_rounded,
                    onPressed: onEdit,
                    child: const Text('编辑'),
                  ),
                ),
                const SizedBox(width: NutriPawSpacing.sm),
                Expanded(
                  child: NutriButton(
                    variant: NutriButtonVariant.destructive,
                    size: NutriButtonSize.small,
                    icon: Icons.delete_outline_rounded,
                    isLoading: deleting,
                    onPressed: deleting ? null : onDelete,
                    child: const Text('删除'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _IngredientForm extends StatefulWidget {
  const _IngredientForm({required this.categories, this.initial, super.key});

  final Ingredient? initial;
  final List<IngredientCategoryItem> categories;

  @override
  State<_IngredientForm> createState() => _IngredientFormState();
}

class _IngredientFormState extends State<_IngredientForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.name ?? '',
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.initial?.note ?? '',
  );
  late String? _category = widget.initial?.category;
  late String? _subCategory = widget.initial?.subCategory;
  late String? _iconKey = widget.initial?.iconKey;
  late final Map<String, TextEditingController> _nutrients = {
    for (final field in _allNutrientFields)
      field.key: TextEditingController(
        text: _initialNutrient(field.key)?.toString() ?? '',
      ),
  };
  var _openGroups = <String, bool>{
    'mineral': false,
    'vitamin': false,
    'fatty': false,
    'other': false,
  };
  String? _nameError;
  String? _categoryError;
  String? _subCategoryError;
  String? _numberError;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    for (final controller in _nutrients.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryOptions = _categoryOptions;
    final subCategoryOptions = _subCategoryOptions;
    final categoryStale =
        _category?.isNotEmpty == true && !categoryOptions.contains(_category);
    final subCategoryStale =
        _subCategory?.isNotEmpty == true &&
        !subCategoryOptions.contains(_subCategory);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FormSection(
          title: '图标',
          child: _IconPicker(
            value: _iconKey,
            ingredientName: _name.text,
            onChanged: (value) => setState(() => _iconKey = value),
          ),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        _FormSection(
          title: '基础信息',
          required: true,
          child: Column(
            children: [
              NutriTextField(
                controller: _name,
                label: '名称',
                hintText: '例如：三文鱼',
                required: true,
                errorText: _nameError,
                onChanged: (_) {
                  if (_nameError != null) {
                    setState(() => _nameError = null);
                  }
                },
              ),
              const SizedBox(height: NutriPawSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: NutriSelect<String>(
                      value: _category,
                      label: '大类别',
                      hintText: categoryOptions.isEmpty ? '暂无分类' : '选择大类',
                      required: true,
                      errorText: _categoryError,
                      options: [
                        for (final option in categoryOptions)
                          NutriSelectOption(value: option, label: option),
                        if (categoryStale)
                          NutriSelectOption(
                            value: _category!,
                            label: '$_category（已不可用）',
                            enabled: false,
                          ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _category = value;
                          _subCategory = null;
                          _categoryError = null;
                          _subCategoryError = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: NutriPawSpacing.sm),
                  Expanded(
                    child: NutriSelect<String>(
                      value: _subCategory,
                      label: '子类别',
                      hintText: _category == null ? '先选大类' : '选择子类',
                      required: true,
                      enabled: _category != null && !categoryStale,
                      errorText: _subCategoryError,
                      options: [
                        for (final option in subCategoryOptions)
                          NutriSelectOption(value: option, label: option),
                        if (subCategoryStale)
                          NutriSelectOption(
                            value: _subCategory!,
                            label: '$_subCategory（已不可用）',
                            enabled: false,
                          ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _subCategory = value;
                          _subCategoryError = null;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NutriPawSpacing.md),
              NutriTextarea(
                controller: _note,
                label: '备注',
                hintText: '可选：计量说明等',
                minLines: 2,
                maxLines: 3,
              ),
            ],
          ),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        _FormSection(
          title: '宏量营养（每 100g）',
          child: _NumberGrid(fields: _macroFields, controllers: _nutrients),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        _NutrientDisclosure(
          title: '矿物质',
          open: _openGroups['mineral'] ?? false,
          onToggle: () => _toggleGroup('mineral'),
          child: _NumberGrid(fields: _mineralFields, controllers: _nutrients),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        _NutrientDisclosure(
          title: '维生素',
          open: _openGroups['vitamin'] ?? false,
          onToggle: () => _toggleGroup('vitamin'),
          child: _NumberGrid(fields: _vitaminFields, controllers: _nutrients),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        _NutrientDisclosure(
          title: '脂肪酸',
          open: _openGroups['fatty'] ?? false,
          onToggle: () => _toggleGroup('fatty'),
          child: _NumberGrid(fields: _fattyFields, controllers: _nutrients),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        _NutrientDisclosure(
          title: '其他',
          open: _openGroups['other'] ?? false,
          onToggle: () => _toggleGroup('other'),
          child: _NumberGrid(fields: _otherFields, controllers: _nutrients),
        ),
        if (_numberError != null) ...[
          const SizedBox(height: NutriPawSpacing.md),
          NutriInlineAlert(
            message: _numberError!,
            variant: NutriBadgeVariant.destructive,
          ),
        ],
      ],
    );
  }

  List<String> get _categoryOptions {
    return {
      for (final item in widget.categories)
        if (item.category.isNotEmpty) item.category,
    }.toList();
  }

  List<String> get _subCategoryOptions {
    final category = _category;
    if (category == null) {
      return const [];
    }
    return {
      for (final item in widget.categories)
        if (item.category == category && item.subCategory.isNotEmpty)
          item.subCategory,
    }.toList();
  }

  List<_NutrientField> get _allNutrientFields => const [
    ..._macroFields,
    ..._mineralFields,
    ..._vitaminFields,
    ..._fattyFields,
    ..._otherFields,
  ];

  double? _initialNutrient(String key) {
    final ingredient = widget.initial;
    if (ingredient == null) {
      return null;
    }
    return switch (key) {
      'calories' => ingredient.calories,
      'protein' => ingredient.protein,
      'fat' => ingredient.fat,
      'carbohydrates' => ingredient.carbohydrates,
      'dietaryFiber' => ingredient.dietaryFiber,
      'water' => ingredient.water,
      'calcium' => ingredient.calcium,
      'phosphorus' => ingredient.phosphorus,
      'iron' => ingredient.iron,
      'zinc' => ingredient.zinc,
      'sodium' => ingredient.sodium,
      'potassium' => ingredient.potassium,
      'magnesium' => ingredient.magnesium,
      'copper' => ingredient.copper,
      'manganese' => ingredient.manganese,
      'iodine' => ingredient.iodine,
      'selenium' => ingredient.selenium,
      'vitaminA' => ingredient.vitaminA,
      'vitaminD' => ingredient.vitaminD,
      'vitaminE' => ingredient.vitaminE,
      'vitaminB1' => ingredient.vitaminB1,
      'epa' => ingredient.epa,
      'dha' => ingredient.dha,
      'epaDha' => ingredient.epaDha,
      'choline' => ingredient.choline,
      'taurine' => ingredient.taurine,
      'cholesterol' => ingredient.cholesterol,
      'boneContent' => ingredient.boneContent,
      _ => null,
    };
  }

  void _toggleGroup(String key) {
    setState(() {
      _openGroups = {..._openGroups, key: !(_openGroups[key] ?? false)};
    });
  }

  void _submit() {
    final name = _name.text.trim();
    final category = _category?.trim() ?? '';
    final subCategory = _subCategory?.trim() ?? '';
    final categoryOptions = _categoryOptions;
    final subCategoryOptions = _subCategoryOptions;
    setState(() {
      _nameError = name.isEmpty ? '请输入食材名称' : null;
      _categoryError = category.isEmpty
          ? '请选择大类别'
          : categoryOptions.contains(category)
          ? null
          : '当前大类别已不可用，请重新选择';
      _subCategoryError = subCategory.isEmpty
          ? '请选择子类别'
          : subCategoryOptions.contains(subCategory)
          ? null
          : '当前子类别已不可用，请重新选择';
      _numberError = null;
    });
    if (_nameError != null ||
        _categoryError != null ||
        _subCategoryError != null) {
      NutriToast.show(
        context,
        _nameError ?? _categoryError ?? _subCategoryError!,
        variant: NutriToastVariant.error,
        id: 'ingredient-validation',
      );
      return;
    }

    final values = <String, double?>{};
    for (final field in _allNutrientFields) {
      final raw = _nutrients[field.key]?.text.trim() ?? '';
      if (raw.isEmpty) {
        values[field.key] = null;
        continue;
      }
      final value = double.tryParse(raw.replaceAll(',', '.'));
      if (value == null || !value.isFinite || value < 0) {
        final message = '营养字段数值无效：${field.label}';
        setState(() => _numberError = message);
        NutriToast.show(
          context,
          message,
          variant: NutriToastVariant.error,
          id: 'ingredient-number-validation',
        );
        return;
      }
      values[field.key] = value;
    }

    Navigator.of(context).pop(
      IngredientDraft(
        name: name,
        category: category,
        subCategory: subCategory,
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        hasNutritionData: values.values.any((value) => value != null),
        iconKey: _iconKey,
        calories: values['calories'],
        protein: values['protein'],
        fat: values['fat'],
        carbohydrates: values['carbohydrates'],
        dietaryFiber: values['dietaryFiber'],
        water: values['water'],
        calcium: values['calcium'],
        phosphorus: values['phosphorus'],
        iron: values['iron'],
        zinc: values['zinc'],
        sodium: values['sodium'],
        potassium: values['potassium'],
        magnesium: values['magnesium'],
        copper: values['copper'],
        manganese: values['manganese'],
        iodine: values['iodine'],
        selenium: values['selenium'],
        vitaminA: values['vitaminA'],
        vitaminD: values['vitaminD'],
        vitaminE: values['vitaminE'],
        vitaminB1: values['vitaminB1'],
        epa: values['epa'],
        dha: values['dha'],
        epaDha: values['epaDha'],
        choline: values['choline'],
        taurine: values['taurine'],
        cholesterol: values['cholesterol'],
        boneContent: values['boneContent'],
      ),
    );
  }
}

class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  _PinnedHeaderDelegate({required this.child, required this.height});

  final Widget child;
  final double height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.height != height;
  }
}

class _IngredientSkeletons extends StatelessWidget {
  const _IngredientSkeletons();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        NutriSkeleton(height: 132),
        SizedBox(height: NutriPawSpacing.md),
        NutriSkeleton(height: 132),
        SizedBox(height: NutriPawSpacing.md),
        NutriSkeleton(height: 132),
      ],
    );
  }
}

class _PetTypeIcon extends StatelessWidget {
  const _PetTypeIcon({required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(NutriPawRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(
          type == 'cat' ? Icons.pets_rounded : Icons.cruelty_free_rounded,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.primary),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: NutriPawColors.textMutedFor(theme.brightness),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _NutrientCell extends StatelessWidget {
  const _NutrientCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: NutriPawColors.textMutedFor(theme.brightness),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _IngredientAvatar extends StatelessWidget {
  const _IngredientAvatar({required this.ingredient, this.size = 40});

  final Ingredient ingredient;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(NutriPawRadius.md),
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Text(
            _iconGlyph(ingredient.iconKey, ingredient.name),
            style: TextStyle(fontSize: size * 0.48),
          ),
        ),
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.child,
    this.required = false,
  });

  final String title;
  final Widget child;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: NutriPawColors.textMutedFor(theme.brightness),
                fontWeight: FontWeight.w900,
              ),
            ),
            if (required)
              const Text(
                ' *',
                style: TextStyle(color: NutriPawColors.destructive),
              ),
          ],
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        child,
      ],
    );
  }
}

class _NutrientDisclosure extends StatelessWidget {
  const _NutrientDisclosure({
    required this.title,
    required this.open,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return NutriDisclosure(
      title: title,
      initiallyExpanded: open,
      onExpansionChanged: (_) => onToggle(),
      child: child,
    );
  }
}

class _NumberGrid extends StatelessWidget {
  const _NumberGrid({required this.fields, required this.controllers});

  final List<_NutrientField> fields;
  final Map<String, TextEditingController> controllers;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: NutriPawSpacing.md,
      crossAxisSpacing: NutriPawSpacing.sm,
      childAspectRatio: 2.15,
      children: [
        for (final field in fields)
          NutriField(
            label: '${field.label} (${field.unit})',
            density: NutriFieldDensity.compact,
            child: TextField(
              controller: controllers[field.key],
              decoration: nutriInputDecoration(
                context,
                hintText: '-',
                density: NutriFieldDensity.compact,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
            ),
          ),
      ],
    );
  }
}

class _IconPicker extends StatelessWidget {
  const _IconPicker({
    required this.value,
    required this.ingredientName,
    required this.onChanged,
  });

  final String? value;
  final String ingredientName;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = const [
      ('emoji:chicken', '🐔'),
      ('emoji:fish', '🐟'),
      ('emoji:pumpkin', '🎃'),
      ('emoji:oats', '🌾'),
      ('emoji:milk', '🥛'),
      ('emoji:egg', '🥚'),
      ('emoji:carrot', '🥕'),
      ('emoji:leafy', '🥬'),
      ('mi:restaurant', '🍽'),
      ('mi:inventory_2', '📦'),
    ];
    return Column(
      children: [
        Row(
          children: [
            _IngredientAvatar(
              ingredient: Ingredient(
                id: 'preview',
                name: ingredientName.isEmpty ? 'Ingredient' : ingredientName,
                category: '',
                iconKey: value,
                isSystem: false,
              ),
              size: 52,
            ),
            const SizedBox(width: NutriPawSpacing.md),
            Expanded(
              child: Text(
                value ?? '未设置（按名称/分类自动推断）',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (value != null)
              TextButton(
                onPressed: () => onChanged(null),
                child: const Text('清除'),
              ),
          ],
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 5,
          mainAxisSpacing: NutriPawSpacing.sm,
          crossAxisSpacing: NutriPawSpacing.sm,
          children: [
            for (final option in options)
              InkWell(
                onTap: () => onChanged(option.$1),
                borderRadius: BorderRadius.circular(NutriPawRadius.md),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: value == option.$1
                        ? Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.18)
                        : Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(NutriPawRadius.md),
                    border: Border.all(
                      color: value == option.$1
                          ? Theme.of(context).colorScheme.primary
                          : NutriPawColors.borderFor(
                              Theme.of(context).brightness,
                            ),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      option.$2,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _NutrientField {
  const _NutrientField(this.key, this.label, this.unit);

  final String key;
  final String label;
  final String unit;
}

String _formatDate(DateTime? date) {
  if (date == null) {
    return '';
  }
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

String _fmt(double? value, String unit) {
  if (value == null) {
    return '-';
  }
  final text = value >= 10
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
  return '$text$unit';
}

String _iconGlyph(String? iconKey, String name) {
  return switch (iconKey) {
    'emoji:chicken' => '🐔',
    'emoji:fish' => '🐟',
    'emoji:pumpkin' => '🎃',
    'emoji:oats' => '🌾',
    'emoji:milk' => '🥛',
    'emoji:egg' => '🥚',
    'emoji:carrot' => '🥕',
    'emoji:leafy' => '🥬',
    'mi:restaurant' => '🍽',
    'mi:inventory_2' => '📦',
    _ => name.isEmpty ? '🍽' : name.characters.first.toUpperCase(),
  };
}
