import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import 'recipes_state.dart';
import 'recipes_view_model.dart';

class RecipesPage extends ConsumerWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesViewModelProvider);
    return DefaultTabController(
      length: 2,
      child: NutriScaffold(
        header: const NutriHeader(
          title: 'Recipes',
          subtitle: 'Saved plans and ingredient library',
          bottom: TabBar(
            tabs: [
              Tab(text: 'Plans'),
              Tab(text: 'Ingredients'),
            ],
          ),
        ),
        body: recipes.when(
          loading: () => const PageSkeleton(),
          error: (error, _) => MainTabContent(
            child: NutriInlineAlert(
              title: 'Recipes unavailable',
              message: error.toString(),
              variant: NutriBadgeVariant.destructive,
            ),
          ),
          data: (state) => _RecipesContent(state: state),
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
    return MainTabContent(
      child: SizedBox(
        height:
            MediaQuery.sizeOf(context).height -
            MediaQuery.paddingOf(context).top -
            210,
        child: TabBarView(
          children: [
            _PlansTab(state: state),
            _IngredientsTab(state: state),
          ],
        ),
      ),
    );
  }
}

class _PlansTab extends ConsumerWidget {
  const _PlansTab({required this.state});

  final RecipesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.plans.isEmpty) {
      return EmptyStateCard(
        icon: Icons.menu_book_rounded,
        title: 'No saved plans',
        message: 'Create a plan to save it here.',
        action: NutriButton(
          icon: Icons.auto_awesome_rounded,
          onPressed: () => context.go('/plan/create'),
          child: const Text('Create plan'),
        ),
      );
    }
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (state.errorMessage != null) ...[
          NutriInlineAlert(
            message: state.errorMessage!,
            variant: NutriBadgeVariant.warning,
          ),
          const SizedBox(height: NutriPawSpacing.md),
        ],
        SectionHeader(
          title: 'Saved plans',
          subtitle:
              '${state.plans.length} plans across ${state.pets.length} pets',
          trailing: NutriButton(
            size: NutriButtonSize.small,
            icon: Icons.add_rounded,
            onPressed: () => context.go('/plan/create'),
            child: const Text('New'),
          ),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        for (final plan in state.plans) ...[
          _PlanCard(plan: plan, state: state),
          const SizedBox(height: NutriPawSpacing.sm),
        ],
      ],
    );
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard({required this.plan, required this.state});

  final DietPlanSummary plan;
  final RecipesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = state.petById(plan.petId);
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  pet == null
                      ? 'Saved nutrition plan'
                      : '${pet.name} nutrition plan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              NutriBadge(
                label: plan.isActive ? 'Active' : 'Saved',
                variant: plan.isActive
                    ? NutriBadgeVariant.success
                    : NutriBadgeVariant.neutral,
              ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.xs),
          Text(
            [
              plan.petBreed ?? plan.petType,
              '${plan.petWeight.toStringAsFixed(1)} kg',
              if (plan.healthStatus?.isNotEmpty == true) plan.healthStatus!,
            ].join(' · '),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          Row(
            children: [
              Expanded(
                child: NutriButton(
                  variant: NutriButtonVariant.outline,
                  onPressed: () =>
                      context.go('/plan/summary?planId=${plan.id}'),
                  child: const Text('View'),
                ),
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              Expanded(
                child: NutriButton(
                  onPressed: plan.isActive
                      ? null
                      : () async {
                          await ref
                              .read(recipesViewModelProvider.notifier)
                              .applyPlan(plan.id);
                          if (context.mounted) {
                            NutriToast.show(
                              context,
                              'Plan applied.',
                              variant: NutriToastVariant.success,
                              id: 'apply-plan',
                            );
                          }
                        },
                  child: const Text('Apply'),
                ),
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              NutriIconButton(
                icon: Icons.delete_rounded,
                tooltip: 'Delete plan',
                variant: NutriButtonVariant.ghost,
                onPressed: () => _deletePlan(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _deletePlan(BuildContext context, WidgetRef ref) async {
    final confirmed = await showNutriConfirmDialog(
      context: context,
      title: 'Delete plan?',
      message: 'This removes the saved plan from your recipe library.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    await ref.read(recipesViewModelProvider.notifier).deletePlan(plan.id);
    if (context.mounted) {
      NutriToast.show(
        context,
        'Plan deleted.',
        variant: NutriToastVariant.success,
        id: 'delete-plan',
      );
    }
  }
}

class _IngredientsTab extends ConsumerStatefulWidget {
  const _IngredientsTab({required this.state});

  final RecipesState state;

  @override
  ConsumerState<_IngredientsTab> createState() => _IngredientsTabState();
}

class _IngredientsTabState extends ConsumerState<_IngredientsTab> {
  late final TextEditingController _search = TextEditingController(
    text: widget.state.keyword,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final ingredients = state.filteredIngredients;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        NutriIngredientFilterBar(
          searchController: _search,
          selectedCategory: state.selectedCategory,
          categories: [
            const NutriSelectOption(value: '', label: 'All categories'),
            for (final category in state.categories)
              NutriSelectOption(value: category, label: category),
          ],
          onSearchChanged: ref
              .read(recipesViewModelProvider.notifier)
              .setKeyword,
          onCategoryChanged: (value) {
            ref
                .read(recipesViewModelProvider.notifier)
                .setCategory(value == null || value.isEmpty ? null : value);
          },
        ),
        const SizedBox(height: NutriPawSpacing.md),
        SectionHeader(
          title: 'Ingredient library',
          subtitle: '${ingredients.length} matching ingredients',
          trailing: NutriButton(
            size: NutriButtonSize.small,
            icon: Icons.add_rounded,
            onPressed: () => _openIngredientSheet(context),
            child: const Text('Add'),
          ),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        if (ingredients.isEmpty)
          const EmptyStateCard(
            icon: Icons.search_off_rounded,
            title: 'No ingredients found',
            message: 'Clear filters or add a custom ingredient.',
          )
        else
          for (final ingredient in ingredients) ...[
            NutriIngredientCard(
              name: ingredient.name,
              category: ingredient.category,
              subtitle: ingredient.macroSummary,
              onTap: () =>
                  _openIngredientSheet(context, ingredient: ingredient),
            ),
            const SizedBox(height: NutriPawSpacing.sm),
          ],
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
      title: ingredient == null ? '新增食材' : '编辑食材',
      subtitle: '维护分类、备注和营养数据状态',
      draggable: true,
      maxHeightFactor: 0.92,
      actions: [
        const NutriSheetCloseButton(label: '取消'),
        NutriButton(
          onPressed: () => formKey.currentState?._submit(),
          child: const Text('保存'),
        ),
      ],
      builder: (context) => _IngredientForm(key: formKey, initial: ingredient),
    );
    if (draft == null) {
      return;
    }
    await ref
        .read(recipesViewModelProvider.notifier)
        .saveIngredient(ingredientId: ingredient?.id, draft: draft);
    if (context.mounted) {
      NutriToast.show(
        context,
        ingredient == null ? 'Ingredient added.' : 'Ingredient updated.',
        variant: NutriToastVariant.success,
        id: 'ingredient-save',
      );
    }
  }
}

class _IngredientForm extends StatefulWidget {
  const _IngredientForm({this.initial, super.key});

  final Ingredient? initial;

  @override
  State<_IngredientForm> createState() => _IngredientFormState();
}

class _IngredientFormState extends State<_IngredientForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.name ?? '',
  );
  late final TextEditingController _category = TextEditingController(
    text: widget.initial?.category ?? '',
  );
  late final TextEditingController _subCategory = TextEditingController(
    text: widget.initial?.subCategory ?? '',
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.initial?.note ?? '',
  );
  late bool _hasNutritionData = widget.initial?.hasNutritionData ?? false;
  String? _nameError;
  String? _categoryError;

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _subCategory.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NutriTextField(
          controller: _name,
          label: '名称',
          hintText: '鸡胸肉',
          required: true,
          errorText: _nameError,
          onChanged: (_) {
            if (_nameError != null) {
              setState(() => _nameError = null);
            }
          },
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriDisclosure(
          title: '基础分类',
          subtitle: '食材库筛选和后续配方分组会使用这些字段',
          initiallyExpanded: true,
          child: Column(
            children: [
              NutriTextField(
                controller: _category,
                label: '主分类',
                hintText: '蛋白质',
                required: true,
                errorText: _categoryError,
                onChanged: (_) {
                  if (_categoryError != null) {
                    setState(() => _categoryError = null);
                  }
                },
              ),
              const SizedBox(height: NutriPawSpacing.md),
              NutriTextField(
                controller: _subCategory,
                label: '子分类',
                hintText: '禽肉',
              ),
            ],
          ),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriDisclosure(
          title: '营养数据',
          subtitle: '完整宏量/微量字段将在食材专项任务补齐',
          initiallyExpanded: true,
          child: Column(
            children: [
              Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('已有营养数据'),
                  subtitle: const Text('用于标记该食材是否可参与精确营养计算'),
                  value: _hasNutritionData,
                  onChanged: (value) =>
                      setState(() => _hasNutritionData = value),
                ),
              ),
              const SizedBox(height: NutriPawSpacing.sm),
              NutriInlineAlert(
                title: '后续字段预留',
                message: '热量、蛋白质、脂肪、碳水、维生素和矿物质分组会在食材 parity 任务继续完善。',
                variant: NutriBadgeVariant.neutral,
              ),
            ],
          ),
        ),
        const SizedBox(height: NutriPawSpacing.lg),
        NutriDisclosure(
          title: '备注',
          subtitle: '记录处理方式、来源或安全提醒',
          child: NutriTextarea(
            controller: _note,
            label: '备注',
            hintText: '可选的处理方式或营养说明',
          ),
        ),
      ],
    );
  }

  void _submit() {
    final name = _name.text.trim();
    final category = _category.text.trim();
    setState(() {
      _nameError = name.isEmpty ? '请输入食材名称' : null;
      _categoryError = category.isEmpty ? '请输入主分类' : null;
    });
    if (name.isEmpty || category.isEmpty) {
      return;
    }
    Navigator.of(context).pop(
      IngredientDraft(
        name: name,
        category: category,
        subCategory: _subCategory.text.trim(),
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        hasNutritionData: _hasNutritionData,
      ),
    );
  }
}
