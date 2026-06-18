import 'package:flutter/material.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import 'shared/nutri_shell.dart';

class DesignSystemDemoPage extends StatefulWidget {
  const DesignSystemDemoPage({super.key});

  @override
  State<DesignSystemDemoPage> createState() => _DesignSystemDemoPageState();
}

class _DesignSystemDemoPageState extends State<DesignSystemDemoPage> {
  final _notesController = TextEditingController();
  final _ingredientSearchController = TextEditingController();
  String? _selectedPet = 'momo';
  String _otp = '';
  DateTime? _date;
  int? _number;
  double? _weight;
  Set<String> _selectedTags = {'active'};
  List<String> _chipValues = const ['Sensitive stomach'];

  @override
  void dispose() {
    _notesController.dispose();
    _ingredientSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Design system')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          _Section(
            title: 'Shell',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: NutriHeader(
                    title: 'Daily dashboard',
                    subtitle: 'Header with safe-area, title, and action slot',
                    right: const NutriBadge(
                      label: 'Demo',
                      variant: NutriBadgeVariant.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                NutriStepIndicator(totalSteps: 3, currentStep: 2),
              ],
            ),
          ),
          _Section(
            title: 'Overlays',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                NutriButton(
                  icon: Icons.notifications_rounded,
                  onPressed: _showSuccessToast,
                  child: const Text('Toast'),
                ),
                NutriButton(
                  variant: NutriButtonVariant.outline,
                  icon: Icons.repeat_rounded,
                  onPressed: _showRepeatedToast,
                  child: const Text('Repeated'),
                ),
                NutriButton(
                  variant: NutriButtonVariant.outline,
                  icon: Icons.sync_rounded,
                  onPressed: _showLoadingToast,
                  child: const Text('Loading'),
                ),
                NutriButton(
                  variant: NutriButtonVariant.secondary,
                  icon: Icons.vertical_align_bottom_rounded,
                  onPressed: _showSheet,
                  child: const Text('Sheet'),
                ),
                NutriButton(
                  variant: NutriButtonVariant.secondary,
                  icon: Icons.lock_clock_rounded,
                  onPressed: _showBusySheet,
                  child: const Text('Busy sheet'),
                ),
                NutriButton(
                  variant: NutriButtonVariant.outline,
                  icon: Icons.warning_rounded,
                  onPressed: _showConfirmDialog,
                  child: const Text('Dialog'),
                ),
                NutriActionMenuButton(
                  title: 'Pet actions',
                  actions: [
                    NutriActionItem(
                      label: 'Edit profile',
                      icon: Icons.edit_rounded,
                      onSelected: () => _toast('Edit selected'),
                    ),
                    NutriActionItem(
                      label: 'Delete pet',
                      icon: Icons.delete_rounded,
                      destructive: true,
                      onSelected: () => _toast('Delete selected'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _Section(
            title: 'Fields',
            child: Column(
              children: [
                NutriTextField(
                  label: 'Meal title',
                  hintText: 'Chicken and rice',
                  prefixIcon: const Icon(Icons.restaurant_rounded),
                  helperText:
                      'Full-width field wrapper with icon and helper text.',
                ),
                const SizedBox(height: 14),
                NutriTextarea(
                  controller: _notesController,
                  label: 'Notes',
                  hintText: 'Add feeding notes',
                ),
                const SizedBox(height: 14),
                NutriSelect<String>(
                  label: 'Current pet',
                  value: _selectedPet,
                  options: const [
                    NutriSelectOption(
                      value: 'momo',
                      label: 'Momo',
                      icon: Icons.pets_rounded,
                    ),
                    NutriSelectOption(
                      value: 'luna',
                      label: 'Luna',
                      icon: Icons.pets_rounded,
                    ),
                  ],
                  onChanged: (value) => setState(() => _selectedPet = value),
                ),
                const SizedBox(height: 14),
                NutriOtpField(
                  label: 'Verification code',
                  value: _otp,
                  length: 6,
                  onChanged: (value) => setState(() => _otp = value),
                  helperText: 'Paste or type a 6 digit code.',
                ),
              ],
            ),
          ),
          _Section(
            title: 'Product components',
            child: Column(
              children: [
                Row(
                  children: const [
                    Expanded(
                      child: NutriMetricCard(
                        label: 'Calories',
                        value: '428',
                        icon: Icons.local_fire_department_rounded,
                        progress: 0.72,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: NutriMetricCard(
                        label: 'Protein',
                        value: '26g',
                        icon: Icons.fitness_center_rounded,
                        progress: 0.54,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                NutriPetCard(
                  pet: const NutriPetOption(
                    id: 'momo',
                    name: 'Momo',
                    subtitle: 'Adult corgi - current plan active',
                  ),
                  isSelected: true,
                  onTap: _showPetSelector,
                  onEdit: () => _toast('Edit pet'),
                  onDelete: () => _toast('Delete pet'),
                ),
                const SizedBox(height: 12),
                NutriMealCard(
                  title: 'Chicken rice bowl',
                  mealType: 'Dinner',
                  calories: '428 kcal',
                  subtitle: 'Tap for detail sheet',
                  completed: true,
                  onTap: _showPlanMealDetail,
                  onToggleComplete: (value) =>
                      _toast(value ? 'Meal done' : 'Meal reopened'),
                ),
                const SizedBox(height: 12),
                NutriIngredientFilterBar(
                  searchController: _ingredientSearchController,
                  selectedCategory: 'protein',
                  categories: const [
                    NutriSelectOption(value: 'protein', label: 'Protein'),
                    NutriSelectOption(value: 'carb', label: 'Carb'),
                    NutriSelectOption(value: 'veg', label: 'Vegetable'),
                  ],
                  onSearchChanged: (value) {},
                  onCategoryChanged: (value) {},
                ),
                const SizedBox(height: 12),
                const NutriIngredientCard(
                  name: 'Chicken breast',
                  category: 'Protein',
                  subtitle: 'Lean protein ingredient',
                ),
                const SizedBox(height: 12),
                NutriButton(
                  fullWidth: true,
                  variant: NutriButtonVariant.outline,
                  icon: Icons.monitor_weight_rounded,
                  onPressed: _showWeightRecord,
                  child: const Text('Weight record sheet'),
                ),
              ],
            ),
          ),
          _Section(
            title: 'Pickers',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                NutriButton(
                  variant: NutriButtonVariant.outline,
                  onPressed: _pickDate,
                  child: Text(_date == null ? 'Date' : _dateLabel),
                ),
                NutriButton(
                  variant: NutriButtonVariant.outline,
                  onPressed: _pickNumber,
                  child: Text(_number == null ? 'Number' : '$_number kcal'),
                ),
                NutriButton(
                  variant: NutriButtonVariant.outline,
                  onPressed: _pickWeight,
                  child: Text(
                    _weight == null
                        ? 'Weight'
                        : '${_weight!.toStringAsFixed(1)} kg',
                  ),
                ),
              ],
            ),
          ),
          _Section(
            title: 'Disclosure',
            child: NutriDisclosure(
              title: 'Meal details',
              subtitle: 'Collapsed by default',
              leading: Icon(
                Icons.expand_circle_down_rounded,
                color: theme.colorScheme.primary,
              ),
              child: const Text(
                'Protein, calories, and feeding notes will use this pattern.',
              ),
            ),
          ),
          _Section(
            title: 'Tags',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NutriTagSelect(
                  selectedValues: _selectedTags,
                  options: const [
                    NutriSelectOption(value: 'active', label: 'Active'),
                    NutriSelectOption(value: 'allergy', label: 'Allergy'),
                    NutriSelectOption(value: 'senior', label: 'Senior'),
                  ],
                  onChanged: (value) => setState(() => _selectedTags = value),
                ),
                const SizedBox(height: 12),
                NutriChipInput(
                  values: _chipValues,
                  onChanged: (values) => setState(() => _chipValues = values),
                ),
              ],
            ),
          ),
          _Section(
            title: 'Loading',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                NutriAvatarRowSkeleton(),
                SizedBox(height: 18),
                NutriSkeletonText(lines: 3),
                SizedBox(height: 18),
                Center(child: NutriLoadingSpinner(label: 'Preparing preview')),
              ],
            ),
          ),
          const _Section(
            title: 'Markdown',
            child: NutriMarkdown(
              data: '''
## Weekly plan note

Momo needs **gentle protein** with steady fiber.

- Keep chicken portions moderate
- Add `pumpkin` when appetite is low
- Review the [detailed plan](https://example.com)

> Agent notes render through the design system wrapper.
''',
            ),
          ),
          _Section(
            title: 'Catalog',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final spec in NutriPrimitiveCatalog.all) ...[
                  Text(spec.name, style: theme.textTheme.labelLarge),
                  const SizedBox(height: 3),
                  Text(
                    spec.flutterDeviation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: NutriPawColors.textMutedFor(theme.brightness),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const NutriSeparator(),
                const SizedBox(height: 10),
                for (final spec in NutriSharedComponentCatalog.all) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          spec.name,
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      NutriBadge(
                        label:
                            spec.status == NutriSharedComponentStatus.deferred
                            ? 'Deferred'
                            : 'Ready',
                        variant:
                            spec.status == NutriSharedComponentStatus.deferred
                            ? NutriBadgeVariant.warning
                            : NutriBadgeVariant.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    spec.consumers.join(', '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: NutriPawColors.textMutedFor(theme.brightness),
                    ),
                  ),
                  if (spec.deferredReason != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      spec.deferredReason!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: NutriPawColors.textMutedFor(theme.brightness),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessToast() {
    NutriToast.show(
      context,
      'Saved meal changes',
      variant: NutriToastVariant.success,
      id: 'demo-save-toast',
    );
  }

  void _showRepeatedToast() {
    NutriToast.show(
      context,
      'Saved meal changes',
      variant: NutriToastVariant.success,
      id: 'demo-repeat-toast',
    );
    NutriToast.show(
      context,
      'Saved meal changes',
      variant: NutriToastVariant.success,
      id: 'demo-repeat-toast',
    );
  }

  Future<void> _showLoadingToast() async {
    final controller = NutriToast.of(context);
    final id = controller.show(
      'Syncing plan draft',
      title: 'Syncing',
      variant: NutriToastVariant.loading,
      id: 'demo-loading-toast',
    );
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) {
      return;
    }
    controller.dismiss(id);
    NutriToast.show(
      context,
      'Plan draft synced',
      variant: NutriToastVariant.success,
      id: 'demo-loading-toast-complete',
    );
  }

  Future<void> _showPetSelector() async {
    final selected = await showNutriPetSelectorSheet(
      context: context,
      selectedPetId: _selectedPet,
      pets: const [
        NutriPetOption(id: 'momo', name: 'Momo', subtitle: 'Adult corgi'),
        NutriPetOption(id: 'luna', name: 'Luna', subtitle: 'Kitten'),
      ],
    );
    if (selected != null && mounted) {
      setState(() => _selectedPet = selected);
      _toast('Selected $selected');
    }
  }

  Future<void> _showWeightRecord() async {
    final result = await showNutriWeightRecordSheet(context: context);
    if (result != null && mounted) {
      setState(() => _weight = result.weightKg);
      _toast('Recorded ${result.weightKg.toStringAsFixed(1)} kg');
    }
  }

  void _showPlanMealDetail() {
    showNutriPlanMealDetailSheet(
      context: context,
      meal: const NutriPlanMealDetail(
        title: 'Chicken rice bowl',
        summary: 'Balanced dinner with gentle carbs and lean protein.',
        ingredients: ['Chicken', 'Rice', 'Pumpkin'],
        nutrition: {'Protein': 0.74, 'Fat': 0.38, 'Fiber': 0.62},
      ),
    );
  }

  void _showSheet() {
    showNutriSheet<void>(
      context: context,
      title: 'Weight record',
      subtitle: 'Safe-area and keyboard-aware bottom sheet',
      actions: [
        const NutriSheetCloseButton(),
        NutriButton(
          onPressed: () {
            Navigator.of(context).pop();
            _toast('Sheet submitted');
          },
          child: const Text('Save'),
        ),
      ],
      builder: (context) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            NutriTextField(
              label: 'Weight',
              hintText: '12.4',
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              suffixIcon: Padding(
                padding: EdgeInsets.all(14),
                child: Text('kg'),
              ),
            ),
            SizedBox(height: 14),
            NutriTextarea(
              label: 'Note',
              hintText: 'Energy, appetite, or other context',
            ),
          ],
        );
      },
    );
  }

  void _showBusySheet() {
    showNutriSheet<void>(
      context: context,
      title: 'Submitting changes',
      subtitle: 'Back, drag, and barrier dismiss are swallowed while busy.',
      busy: true,
      builder: (context) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const NutriInlineAlert(
              message: 'The submit button can still close this demo sheet.',
              variant: NutriBadgeVariant.info,
            ),
            const SizedBox(height: 14),
            NutriButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Finish demo submit'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showConfirmDialog() async {
    final confirmed = await showNutriConfirmDialog(
      context: context,
      title: 'Delete draft?',
      message: 'This removes the local draft and cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
      onConfirm: () async {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        return true;
      },
    );
    if (!mounted) {
      return;
    }
    if (confirmed) {
      _toast('Draft deleted');
    }
  }

  Future<void> _pickDate() async {
    final value = await showNutriDatePicker(
      context: context,
      initialDate: _date,
    );
    if (value != null && mounted) {
      setState(() => _date = value);
    }
  }

  Future<void> _pickNumber() async {
    final value = await showNutriNumberPicker(
      context: context,
      min: 100,
      max: 1200,
      step: 50,
      initialValue: _number,
      title: 'Daily calories',
      suffix: ' kcal',
    );
    if (value != null && mounted) {
      setState(() => _number = value);
    }
  }

  Future<void> _pickWeight() async {
    final value = await showNutriWeightPicker(
      context: context,
      initialValue: _weight,
    );
    if (value != null && mounted) {
      setState(() => _weight = value);
    }
  }

  void _toast(String message) {
    NutriToast.show(context, message, variant: NutriToastVariant.info);
  }

  String get _dateLabel {
    final date = _date!;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: NutriPawCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
