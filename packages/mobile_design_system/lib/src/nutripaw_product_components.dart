import 'package:flutter/material.dart';

import 'nutripaw_button.dart';
import 'nutripaw_card.dart';
import 'nutripaw_colors.dart';
import 'nutripaw_components.dart';
import 'nutripaw_field.dart';
import 'nutripaw_menu.dart';
import 'nutripaw_picker.dart';
import 'nutripaw_sheet.dart';
import 'nutripaw_theme.dart';

class NutriPetOption {
  const NutriPetOption({
    required this.id,
    required this.name,
    this.subtitle,
    this.image,
    this.speciesIcon = Icons.pets_rounded,
  });

  final String id;
  final String name;
  final String? subtitle;
  final ImageProvider? image;
  final IconData speciesIcon;
}

class NutriPetAvatar extends StatelessWidget {
  const NutriPetAvatar({
    required this.name,
    this.image,
    this.icon = Icons.pets_rounded,
    this.size = 52,
    super.key,
  });

  final String name;
  final ImageProvider? image;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: name,
      image: true,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.22),
        foregroundColor: NutriPawColors.textMainFor(theme.brightness),
        backgroundImage: image,
        child: image == null
            ? Icon(icon, size: size * 0.46, color: theme.colorScheme.primary)
            : null,
      ),
    );
  }
}

class NutriPetCard extends StatelessWidget {
  const NutriPetCard({
    required this.pet,
    this.isSelected = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
    super.key,
  });

  final NutriPetOption pet;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return NutriPawCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          NutriPetAvatar(
            name: pet.name,
            image: pet.image,
            icon: pet.speciesIcon,
          ),
          const SizedBox(width: NutriPawSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        pet.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: NutriPawSpacing.sm),
                      const NutriBadge(
                        label: 'Current',
                        variant: NutriBadgeVariant.primary,
                      ),
                    ],
                  ],
                ),
                if (pet.subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    pet.subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: NutriPawColors.textMutedFor(theme.brightness),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onEdit != null || onDelete != null)
            NutriActionMenuButton(
              title: pet.name,
              actions: [
                if (onEdit != null)
                  NutriActionItem(
                    label: 'Edit',
                    icon: Icons.edit_rounded,
                    onSelected: onEdit!,
                  ),
                if (onDelete != null)
                  NutriActionItem(
                    label: 'Delete',
                    icon: Icons.delete_rounded,
                    destructive: true,
                    onSelected: onDelete!,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

Future<String?> showNutriPetSelectorSheet({
  required BuildContext context,
  required List<NutriPetOption> pets,
  String? selectedPetId,
}) {
  return showNutriSheet<String>(
    context: context,
    title: 'Choose pet',
    builder: (context) {
      return Column(
        children: [
          for (final pet in pets) ...[
            NutriListRow(
              title: pet.name,
              subtitle: pet.subtitle,
              leading: NutriPetAvatar(
                name: pet.name,
                image: pet.image,
                icon: pet.speciesIcon,
              ),
              trailing: selectedPetId == pet.id
                  ? Icon(
                      Icons.check_circle_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
              onTap: () => Navigator.of(context).pop(pet.id),
            ),
            const SizedBox(height: NutriPawSpacing.sm),
          ],
        ],
      );
    },
  );
}

class NutriMealCard extends StatelessWidget {
  const NutriMealCard({
    required this.title,
    required this.mealType,
    required this.calories,
    this.subtitle,
    this.completed = false,
    this.onToggleComplete,
    this.onTap,
    super.key,
  });

  final String title;
  final String mealType;
  final String calories;
  final String? subtitle;
  final bool completed;
  final ValueChanged<bool>? onToggleComplete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return NutriPawCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: NutriPawColors.secondary.withValues(alpha: 0.38),
              borderRadius: BorderRadius.circular(NutriPawRadius.lg),
            ),
            child: const Padding(
              padding: EdgeInsets.all(11),
              child: Icon(Icons.restaurant_rounded),
            ),
          ),
          const SizedBox(width: NutriPawSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: NutriPawSpacing.sm),
                    NutriBadge(
                      label: mealType,
                      variant: NutriBadgeVariant.info,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle ?? calories,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: NutriPawColors.textMutedFor(theme.brightness),
                  ),
                ),
              ],
            ),
          ),
          Checkbox(
            value: completed,
            onChanged: onToggleComplete == null
                ? null
                : (value) => onToggleComplete!(value ?? false),
          ),
        ],
      ),
    );
  }
}

class NutriIngredientIcon extends StatelessWidget {
  const NutriIngredientIcon({
    required this.name,
    this.image,
    this.icon = Icons.eco_rounded,
    this.size = 44,
    super.key,
  });

  final String name;
  final ImageProvider? image;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: name,
      image: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NutriPawColors.accentBlue.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(NutriPawRadius.lg),
        ),
        child: SizedBox.square(
          dimension: size,
          child: image == null
              ? Icon(icon, color: NutriPawColors.info)
              : ClipRRect(
                  borderRadius: BorderRadius.circular(NutriPawRadius.lg),
                  child: Image(image: image!, fit: BoxFit.cover),
                ),
        ),
      ),
    );
  }
}

class NutriIngredientCard extends StatelessWidget {
  const NutriIngredientCard({
    required this.name,
    required this.category,
    this.subtitle,
    this.image,
    this.onTap,
    super.key,
  });

  final String name;
  final String category;
  final String? subtitle;
  final ImageProvider? image;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return NutriListRow(
      title: name,
      subtitle: subtitle,
      leading: NutriIngredientIcon(name: name, image: image),
      trailing: NutriBadge(label: category, variant: NutriBadgeVariant.neutral),
      onTap: onTap,
    );
  }
}

class NutriIngredientFilterBar extends StatelessWidget {
  const NutriIngredientFilterBar({
    required this.searchController,
    required this.categories,
    this.selectedCategory,
    this.onSearchChanged,
    this.onCategoryChanged,
    super.key,
  });

  final TextEditingController searchController;
  final List<NutriSelectOption<String>> categories;
  final String? selectedCategory;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String?>? onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        NutriTextField(
          controller: searchController,
          hintText: 'Search ingredients',
          prefixIcon: const Icon(Icons.search_rounded),
          onChanged: onSearchChanged,
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        NutriSelect<String>(
          value: selectedCategory,
          hintText: 'Category',
          options: categories,
          onChanged: onCategoryChanged,
        ),
      ],
    );
  }
}

class NutriWeightRecordData {
  const NutriWeightRecordData({
    required this.weightKg,
    required this.date,
    this.note,
  });

  final double weightKg;
  final DateTime date;
  final String? note;
}

Future<NutriWeightRecordData?> showNutriWeightRecordSheet({
  required BuildContext context,
  NutriWeightRecordData? initialValue,
  String? petName,
  String? petSubtitle,
}) {
  final formKey = GlobalKey<_NutriWeightRecordFormState>();
  return showNutriSheet<NutriWeightRecordData>(
    context: context,
    title: '记录体重',
    subtitle: petName == null
        ? '为当前宠物记录体重变化'
        : [
            petName,
            if (petSubtitle?.isNotEmpty == true) petSubtitle,
          ].join(' · '),
    actions: [
      const NutriSheetCloseButton(label: '取消'),
      NutriButton(
        onPressed: () => formKey.currentState?._submit(),
        child: const Text('保存'),
      ),
    ],
    builder: (context) =>
        _NutriWeightRecordForm(key: formKey, initialValue: initialValue),
  );
}

class _NutriWeightRecordForm extends StatefulWidget {
  const _NutriWeightRecordForm({this.initialValue, super.key});

  final NutriWeightRecordData? initialValue;

  @override
  State<_NutriWeightRecordForm> createState() => _NutriWeightRecordFormState();
}

class _NutriWeightRecordFormState extends State<_NutriWeightRecordForm> {
  late final TextEditingController _weightController = TextEditingController(
    text: widget.initialValue?.weightKg.toStringAsFixed(1) ?? '',
  );
  late final TextEditingController _noteController = TextEditingController(
    text: widget.initialValue?.note ?? '',
  );
  late DateTime _date = widget.initialValue?.date ?? DateTime.now();
  late double? _weightKg = widget.initialValue?.weightKg;
  String? _errorText;

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NutriTextField(
          controller: _weightController,
          label: '体重',
          hintText: '12.4',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _errorText,
          suffixIcon: const Padding(
            padding: EdgeInsets.all(14),
            child: Text('kg'),
          ),
          onChanged: (value) {
            _weightKg = double.tryParse(value.trim());
            if (_errorText != null) {
              setState(() => _errorText = null);
            }
          },
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        NutriButton(
          variant: NutriButtonVariant.outline,
          icon: Icons.monitor_weight_rounded,
          onPressed: _pickWeight,
          child: Text(_weightKg == null ? '用刻度选择体重' : _weightLabel),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriButton(
          variant: NutriButtonVariant.outline,
          icon: Icons.calendar_today_rounded,
          onPressed: _pickDate,
          child: Text(_dateLabel),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriTextarea(
          controller: _noteController,
          label: '备注',
          hintText: '食欲、精神状态或其他观察',
        ),
      ],
    );
  }

  Future<void> _pickWeight() async {
    final value = await showNutriWeightPicker(
      context: context,
      initialValue: _weightKg,
    );
    if (value != null && mounted) {
      setState(() {
        _weightKg = value;
        _weightController.text = value.toStringAsFixed(1);
        _errorText = null;
      });
    }
  }

  Future<void> _pickDate() async {
    final value = await showNutriDatePicker(
      context: context,
      initialDate: _date,
      lastDate: DateTime.now(),
    );
    if (value != null && mounted) {
      setState(() => _date = value);
    }
  }

  void _submit() {
    final weight = _weightKg ?? double.tryParse(_weightController.text.trim());
    if (weight == null || weight <= 0) {
      setState(() => _errorText = '请输入有效体重');
      return;
    }
    Navigator.of(context).pop(
      NutriWeightRecordData(
        weightKg: weight,
        date: _date,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      ),
    );
  }

  String get _weightLabel => '${_weightKg!.toStringAsFixed(1)} kg';

  String get _dateLabel {
    return '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';
  }
}

class NutriPlanMealDetail {
  const NutriPlanMealDetail({
    required this.title,
    required this.summary,
    required this.ingredients,
    required this.nutrition,
  });

  final String title;
  final String summary;
  final List<String> ingredients;
  final Map<String, double> nutrition;
}

Future<void> showNutriPlanMealDetailSheet({
  required BuildContext context,
  required NutriPlanMealDetail meal,
}) {
  return showNutriSheet<void>(
    context: context,
    title: meal.title,
    subtitle: meal.summary,
    builder: (context) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ingredients', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: NutriPawSpacing.sm),
          Wrap(
            spacing: NutriPawSpacing.sm,
            runSpacing: NutriPawSpacing.sm,
            children: [
              for (final ingredient in meal.ingredients)
                NutriBadge(
                  label: ingredient,
                  variant: NutriBadgeVariant.neutral,
                ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          Text('Nutrition', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: NutriPawSpacing.sm),
          for (final entry in meal.nutrition.entries) ...[
            Row(
              children: [
                Expanded(child: Text(entry.key)),
                Text('${(entry.value * 100).round()}%'),
              ],
            ),
            const SizedBox(height: NutriPawSpacing.xs),
            NutriProgressBar(value: entry.value),
            const SizedBox(height: NutriPawSpacing.sm),
          ],
        ],
      );
    },
  );
}
