import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import 'calendar_state.dart';
import 'calendar_view_model.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendar = ref.watch(calendarViewModelProvider);
    return NutriScaffold(
      header: NutriHeader(
        title: 'Calendar',
        subtitle: 'Meals, todos, and care reminders',
        right: NutriIconButton(
          icon: Icons.ios_share_rounded,
          tooltip: 'Export calendar',
          onPressed: () => NutriToast.show(
            context,
            'Native calendar write is deferred; manual export entry is preserved.',
            variant: NutriToastVariant.info,
            id: 'calendar-export',
          ),
        ),
      ),
      body: calendar.when(
        loading: () => const PageSkeleton(),
        error: (error, _) => MainTabContent(
          child: NutriInlineAlert(
            title: 'Calendar unavailable',
            message: error.toString(),
            variant: NutriBadgeVariant.destructive,
          ),
        ),
        data: (state) => _CalendarContent(state: state),
      ),
    );
  }
}

class _CalendarContent extends ConsumerWidget {
  const _CalendarContent({required this.state});

  final CalendarState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          _MonthHeader(state: state),
          const SizedBox(height: NutriPawSpacing.md),
          _CalendarGrid(state: state),
          const SizedBox(height: NutriPawSpacing.lg),
          _TodoPanel(state: state),
        ],
      ),
    );
  }
}

class _MonthHeader extends ConsumerWidget {
  const _MonthHeader({required this.state});

  final CalendarState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title =
        '${state.focusedMonth.year}-${state.focusedMonth.month.toString().padLeft(2, '0')}';
    return NutriPawCard(
      child: Row(
        children: [
          NutriIconButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Previous month',
            onPressed: () {
              ref
                  .read(calendarViewModelProvider.notifier)
                  .selectMonth(
                    DateTime(
                      state.focusedMonth.year,
                      state.focusedMonth.month - 1,
                    ),
                  );
            },
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                Text(
                  state.selectedPet?.name ?? 'No pet selected',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: NutriPawColors.textMutedFor(
                      Theme.of(context).brightness,
                    ),
                  ),
                ),
              ],
            ),
          ),
          NutriIconButton(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Next month',
            onPressed: () {
              ref
                  .read(calendarViewModelProvider.notifier)
                  .selectMonth(
                    DateTime(
                      state.focusedMonth.year,
                      state.focusedMonth.month + 1,
                    ),
                  );
            },
          ),
        ],
      ),
    );
  }
}

class _CalendarGrid extends ConsumerWidget {
  const _CalendarGrid({required this.state});

  final CalendarState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = DateTime(state.focusedMonth.year, state.focusedMonth.month);
    final daysInMonth = DateTime(
      state.focusedMonth.year,
      state.focusedMonth.month + 1,
      0,
    ).day;
    final leadingEmpty = first.weekday - 1;
    final entriesByDate = {
      for (final entry in state.calendarDays) entry.date: entry,
    };
    final totalCells = leadingEmpty + daysInMonth;
    return NutriPawCard(
      child: Column(
        children: [
          Row(
            children: [
              for (final label in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(child: Center(child: Text(label))),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              if (index < leadingEmpty) {
                return const SizedBox.shrink();
              }
              final dayNumber = index - leadingEmpty + 1;
              final day = DateTime(
                state.focusedMonth.year,
                state.focusedMonth.month,
                dayNumber,
              );
              final apiDate = formatApiDate(day);
              final entry = entriesByDate[apiDate];
              final selected = apiDate == formatApiDate(state.selectedDate);
              return _CalendarDayCell(
                day: dayNumber,
                selected: selected,
                completionRate: entry?.completionRate ?? 0,
                hasPlan: entry?.hasPlan ?? false,
                onTap: () => ref
                    .read(calendarViewModelProvider.notifier)
                    .selectDate(day),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.day,
    required this.selected,
    required this.completionRate,
    required this.hasPlan,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final double completionRate;
  final bool hasPlan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : hasPlan
        ? NutriPawColors.primary.withValues(alpha: 0.18)
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NutriPawRadius.md),
      child: Ink(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(NutriPawRadius.md),
          border: Border.all(color: NutriPawColors.borderFor(theme.brightness)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$day',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            Positioned(
              left: 6,
              right: 6,
              bottom: 5,
              child: NutriProgressBar(value: completionRate, height: 4),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodoPanel extends ConsumerWidget {
  const _TodoPanel({required this.state});

  final CalendarState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = state.selectedTodos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Todos',
          subtitle: formatDisplayDate(state.selectedDate),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NutriIconButton(
                icon: Icons.dashboard_rounded,
                tooltip: 'Daily dashboard',
                onPressed: () => context.go('/dashboard/daily'),
              ),
              const SizedBox(width: NutriPawSpacing.xs),
              NutriButton(
                size: NutriButtonSize.small,
                icon: Icons.add_rounded,
                onPressed: () => _openTodoSheet(context, ref),
                child: const Text('Add'),
              ),
            ],
          ),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        if (todos.isEmpty)
          EmptyStateCard(
            icon: Icons.event_available_rounded,
            title: 'Nothing scheduled',
            message: 'Add feeding, grooming, health, or shopping reminders.',
            action: NutriButton(
              icon: Icons.add_rounded,
              onPressed: () => _openTodoSheet(context, ref),
              child: const Text('New todo'),
            ),
          )
        else
          for (final todo in todos) ...[
            NutriListRow(
              title: todo.title,
              subtitle: [
                if (todo.dueTime != null) todo.dueTime!,
                todo.category,
                todo.priority,
              ].join(' · '),
              leading: Icon(categoryIcon(todo.category)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: todo.isCompleted,
                    onChanged: (value) async {
                      await ref
                          .read(calendarViewModelProvider.notifier)
                          .toggleTodo(todo, value ?? false);
                      if (context.mounted) {
                        NutriToast.show(
                          context,
                          value == true ? 'Todo completed.' : 'Todo reopened.',
                          variant: NutriToastVariant.success,
                          id: 'todo-${todo.id}',
                        );
                      }
                    },
                  ),
                  NutriActionMenuButton(
                    title: todo.title,
                    actions: [
                      NutriActionItem(
                        label: 'Edit',
                        icon: Icons.edit_rounded,
                        onSelected: () =>
                            _openTodoSheet(context, ref, todo: todo),
                      ),
                      NutriActionItem(
                        label: 'Delete',
                        icon: Icons.delete_rounded,
                        destructive: true,
                        onSelected: () => _confirmDelete(context, ref, todo),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: NutriPawSpacing.sm),
          ],
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TodoItem todo,
  ) async {
    final confirmed = await showNutriConfirmDialog(
      context: context,
      title: 'Delete todo?',
      message: 'This removes "${todo.title}" from the selected day.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    await ref.read(calendarViewModelProvider.notifier).deleteTodo(todo.id);
    if (context.mounted) {
      NutriToast.show(
        context,
        'Todo deleted.',
        variant: NutriToastVariant.success,
        id: 'todo-delete',
      );
    }
  }

  Future<void> _openTodoSheet(
    BuildContext context,
    WidgetRef ref, {
    TodoItem? todo,
  }) async {
    final formKey = GlobalKey<_TodoFormState>();
    final draft = await showNutriSheet<TodoDraft>(
      context: context,
      title: todo == null ? '新建待办' : '编辑待办',
      subtitle: '设置日期、宠物、优先级和提醒类型',
      draggable: true,
      maxHeightFactor: 0.9,
      actions: [
        const NutriSheetCloseButton(label: '取消'),
        NutriButton(
          onPressed: () => formKey.currentState?._submit(),
          child: const Text('保存'),
        ),
      ],
      builder: (context) => _TodoForm(
        key: formKey,
        initial: todo,
        pets: state.pets,
        selectedDate: state.selectedDate,
        selectedPetId: state.selectedPetId,
      ),
    );
    if (draft == null) {
      return;
    }
    await ref
        .read(calendarViewModelProvider.notifier)
        .saveTodo(todoId: todo?.id, draft: draft);
    if (context.mounted) {
      NutriToast.show(
        context,
        todo == null ? 'Todo created.' : 'Todo updated.',
        variant: NutriToastVariant.success,
        id: 'todo-save',
      );
    }
  }
}

class _TodoForm extends StatefulWidget {
  const _TodoForm({
    required this.selectedDate,
    required this.pets,
    this.selectedPetId,
    this.initial,
    super.key,
  });

  final DateTime selectedDate;
  final List<Pet> pets;
  final String? selectedPetId;
  final TodoItem? initial;

  @override
  State<_TodoForm> createState() => _TodoFormState();
}

class _TodoFormState extends State<_TodoForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.initial?.title ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.initial?.description ?? '',
  );
  late final TextEditingController _time = TextEditingController(
    text: widget.initial?.dueTime ?? '',
  );
  late DateTime? _date = _initialDate;
  late String? _petId = widget.initial?.petId ?? widget.selectedPetId;
  late bool _isAllDay = widget.initial?.isAllDay ?? true;
  late String _category = widget.initial?.category ?? 'feeding';
  late String _priority = widget.initial?.priority ?? 'medium';
  String? _titleError;
  String? _dateError;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NutriTextField(
          controller: _title,
          label: '标题',
          hintText: '疫苗提醒',
          required: true,
          errorText: _titleError,
          onChanged: (_) {
            if (_titleError != null) {
              setState(() => _titleError = null);
            }
          },
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriTextarea(
          controller: _description,
          label: '备注',
          hintText: '护理细节、购买清单或注意事项',
        ),
        const SizedBox(height: NutriPawSpacing.md),
        _PetAssociationField(
          pets: widget.pets,
          selectedPetId: _petId,
          onChanged: (value) => setState(() => _petId = value),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriField(
          label: '日期',
          required: true,
          errorText: _dateError,
          child: NutriButton(
            variant: NutriButtonVariant.outline,
            icon: Icons.calendar_today_rounded,
            onPressed: _pickDate,
            child: Text(_date == null ? '选择日期' : formatDisplayDate(_date!)),
          ),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        Material(
          color: Colors.transparent,
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('全天'),
            subtitle: const Text('关闭后可填写具体时间'),
            value: _isAllDay,
            onChanged: (value) => setState(() => _isAllDay = value),
          ),
        ),
        AnimatedSwitcher(
          duration: NutriPawMotion.control,
          child: _isAllDay
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: NutriPawSpacing.sm),
                  child: NutriTextField(
                    controller: _time,
                    label: '时间',
                    hintText: '09:30',
                    prefixIcon: const Icon(Icons.schedule_rounded),
                    onSubmitted: (_) => _submit(),
                  ),
                ),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        _ChipChoiceField(
          label: '优先级',
          value: _priority,
          options: const [
            _ChoiceOption('low', '低', Icons.keyboard_arrow_down_rounded),
            _ChoiceOption('medium', '中', Icons.drag_handle_rounded),
            _ChoiceOption('high', '高', Icons.priority_high_rounded),
          ],
          onChanged: (value) => setState(() => _priority = value),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        _ChipChoiceField(
          label: '分类',
          value: _category,
          options: const [
            _ChoiceOption('feeding', '喂食', Icons.restaurant_rounded),
            _ChoiceOption('health', '健康', Icons.medical_services_rounded),
            _ChoiceOption('grooming', '护理', Icons.spa_rounded),
            _ChoiceOption('shopping', '采购', Icons.shopping_bag_rounded),
            _ChoiceOption('other', '其他', Icons.more_horiz_rounded),
          ],
          onChanged: (value) => setState(() => _category = value),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final value = await showNutriDatePicker(
      context: context,
      initialDate: _date ?? widget.selectedDate,
    );
    if (value != null && mounted) {
      setState(() {
        _date = value;
        _dateError = null;
      });
    }
  }

  void _submit() {
    final title = _title.text.trim();
    final date = _date;
    setState(() {
      _titleError = title.isEmpty ? '请输入待办标题' : null;
      _dateError = date == null ? '请选择日期' : null;
    });
    if (title.isEmpty || date == null) {
      return;
    }
    Navigator.of(context).pop(
      TodoDraft(
        title: title,
        description: _description.text.trim().isEmpty
            ? null
            : _description.text.trim(),
        petId: _petId,
        dueDate: formatApiDate(date),
        dueTime: _isAllDay || _time.text.trim().isEmpty
            ? null
            : _time.text.trim(),
        isAllDay: _isAllDay,
        priority: _priority,
        category: _category,
      ),
    );
  }

  DateTime get _initialDate {
    final dueDate = widget.initial?.dueDate;
    if (dueDate == null || dueDate.isEmpty) {
      return widget.selectedDate;
    }
    return DateTime.tryParse(dueDate) ?? widget.selectedDate;
  }
}

class _PetAssociationField extends StatelessWidget {
  const _PetAssociationField({
    required this.pets,
    required this.selectedPetId,
    required this.onChanged,
  });

  final List<Pet> pets;
  final String? selectedPetId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return NutriField(
      label: '关联宠物',
      helperText: pets.isEmpty ? '暂无宠物时可先保存为通用待办' : null,
      child: Wrap(
        spacing: NutriPawSpacing.sm,
        runSpacing: NutriPawSpacing.sm,
        children: [
          ChoiceChip(
            label: const Text('不关联'),
            selected: selectedPetId == null,
            onSelected: (_) => onChanged(null),
          ),
          for (final pet in pets)
            ChoiceChip(
              avatar: Icon(_petTypeIcon(pet.type), size: 18),
              label: Text(pet.name),
              selected: selectedPetId == pet.id,
              onSelected: (_) => onChanged(pet.id),
            ),
        ],
      ),
    );
  }
}

class _ChipChoiceField extends StatelessWidget {
  const _ChipChoiceField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<_ChoiceOption> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return NutriField(
      label: label,
      child: Wrap(
        spacing: NutriPawSpacing.sm,
        runSpacing: NutriPawSpacing.sm,
        children: [
          for (final option in options)
            ChoiceChip(
              avatar: Icon(option.icon, size: 18),
              label: Text(option.label),
              selected: value == option.value,
              onSelected: (_) => onChanged(option.value),
            ),
        ],
      ),
    );
  }
}

class _ChoiceOption {
  const _ChoiceOption(this.value, this.label, this.icon);

  final String value;
  final String label;
  final IconData icon;
}

IconData _petTypeIcon(String type) {
  return switch (type.toLowerCase()) {
    'cat' => Icons.cruelty_free_rounded,
    'dog' => Icons.pets_rounded,
    _ => Icons.pets_rounded,
  };
}
