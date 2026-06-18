import 'package:flutter/material.dart';

import 'nutripaw_button.dart';
import 'nutripaw_colors.dart';
import 'nutripaw_sheet.dart';
import 'nutripaw_theme.dart';

class NutriPickerOption<T> {
  const NutriPickerOption({required this.value, required this.label});

  final T value;
  final String label;
}

Future<DateTime?> showNutriDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initialDate ?? now,
    firstDate: firstDate ?? DateTime(now.year - 5),
    lastDate: lastDate ?? DateTime(now.year + 5),
    builder: (context, child) {
      final theme = Theme.of(context);
      return Theme(
        data: theme.copyWith(
          datePickerTheme: theme.datePickerTheme.copyWith(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(NutriPawRadius.xl),
            ),
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
  );
}

Future<int?> showNutriNumberPicker({
  required BuildContext context,
  required int min,
  required int max,
  int? initialValue,
  int step = 1,
  String title = 'Choose a number',
  String? subtitle,
  String suffix = '',
}) {
  final options = <NutriPickerOption<int>>[
    for (var value = min; value <= max; value += step)
      NutriPickerOption(value: value, label: '$value$suffix'),
  ];

  return showNutriWheelPicker<int>(
    context: context,
    title: title,
    subtitle: subtitle,
    options: options,
    initialValue: initialValue,
  );
}

Future<double?> showNutriWeightPicker({
  required BuildContext context,
  double minKg = 1,
  double maxKg = 80,
  double stepKg = 0.1,
  double? initialValue,
}) {
  final count = ((maxKg - minKg) / stepKg).round();
  final options = <NutriPickerOption<double>>[
    for (var index = 0; index <= count; index++)
      NutriPickerOption(
        value: double.parse((minKg + index * stepKg).toStringAsFixed(1)),
        label: '${(minKg + index * stepKg).toStringAsFixed(1)} kg',
      ),
  ];

  return showNutriWheelPicker<double>(
    context: context,
    title: 'Record weight',
    subtitle: 'Wheel picker matches the mobile weight sheet interaction.',
    options: options,
    initialValue: initialValue,
  );
}

Future<T?> showNutriWheelPicker<T>({
  required BuildContext context,
  required List<NutriPickerOption<T>> options,
  required String title,
  String? subtitle,
  T? initialValue,
}) {
  assert(options.isNotEmpty);

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return _NutriWheelPickerSheet<T>(
        title: title,
        subtitle: subtitle,
        options: options,
        initialValue: initialValue,
      );
    },
  );
}

class _NutriWheelPickerSheet<T> extends StatefulWidget {
  const _NutriWheelPickerSheet({
    required this.title,
    required this.options,
    this.subtitle,
    this.initialValue,
  });

  final String title;
  final String? subtitle;
  final List<NutriPickerOption<T>> options;
  final T? initialValue;

  @override
  State<_NutriWheelPickerSheet<T>> createState() =>
      _NutriWheelPickerSheetState<T>();
}

class _NutriWheelPickerSheetState<T> extends State<_NutriWheelPickerSheet<T>> {
  late var _selectedIndex = _initialIndex;
  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: _selectedIndex);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return NutriSheet(
      title: widget.title,
      subtitle: widget.subtitle,
      scrollable: false,
      actions: [
        NutriButton(
          variant: NutriButtonVariant.ghost,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        NutriButton(
          onPressed: () =>
              Navigator.of(context).pop(widget.options[_selectedIndex].value),
          child: const Text('Done'),
        ),
      ],
      child: SizedBox(
        height: 204,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: NutriPawColors.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(NutriPawRadius.lg),
                border: Border.all(
                  color: NutriPawColors.primary.withValues(alpha: 0.38),
                ),
              ),
              child: const SizedBox(height: 44, width: double.infinity),
            ),
            ListWheelScrollView.useDelegate(
              controller: _controller,
              itemExtent: 44,
              physics: const FixedExtentScrollPhysics(),
              perspective: 0.002,
              diameterRatio: 1.25,
              onSelectedItemChanged: (index) {
                setState(() => _selectedIndex = index);
              },
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: widget.options.length,
                builder: (context, index) {
                  final selected = index == _selectedIndex;
                  return Center(
                    child: Text(
                      widget.options[index].label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: selected
                            ? NutriPawColors.textMainFor(theme.brightness)
                            : NutriPawColors.textMutedFor(theme.brightness),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  int get _initialIndex {
    final initialValue = widget.initialValue;
    if (initialValue == null) {
      return 0;
    }
    final index = widget.options.indexWhere(
      (option) => option.value == initialValue,
    );
    return index == -1 ? 0 : index;
  }
}
