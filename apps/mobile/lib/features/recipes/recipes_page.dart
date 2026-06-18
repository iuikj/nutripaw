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
    final draft = await showNutriSheet<IngredientDraft>(
      context: context,
      title: ingredient == null ? 'New ingredient' : 'Edit ingredient',
      builder: (context) => _IngredientForm(initial: ingredient),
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
  const _IngredientForm({this.initial});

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
  late final TextEditingController _note = TextEditingController(
    text: widget.initial?.note ?? '',
  );

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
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
          label: 'Name',
          hintText: 'Chicken breast',
          required: true,
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriTextField(
          controller: _category,
          label: 'Category',
          hintText: 'Protein',
          required: true,
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriTextarea(
          controller: _note,
          label: 'Note',
          hintText: 'Optional preparation or nutrition context',
        ),
        const SizedBox(height: NutriPawSpacing.lg),
        NutriButton(
          fullWidth: true,
          icon: Icons.check_rounded,
          onPressed: () {
            final name = _name.text.trim();
            final category = _category.text.trim();
            if (name.isEmpty || category.isEmpty) {
              return;
            }
            Navigator.of(context).pop(
              IngredientDraft(
                name: name,
                category: category,
                note: _note.text.trim().isEmpty ? null : _note.text.trim(),
                hasNutritionData: widget.initial?.hasNutritionData ?? false,
              ),
            );
          },
          child: const Text('Save ingredient'),
        ),
      ],
    );
  }
}
