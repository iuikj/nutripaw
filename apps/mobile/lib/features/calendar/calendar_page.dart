import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import 'calendar_export_service.dart';
import 'calendar_state.dart';
import 'calendar_view_model.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendar = ref.watch(calendarViewModelProvider);
    final state = calendar.valueOrNull;
    return NutriScaffold(
      header: NutriHeader(
        title: '饮食日历',
        subtitle: state == null ? '点击日期管理待办' : _headerSubtitle(state),
        onBack: () => context.go('/'),
        right: NutriIconButton(
          icon: Icons.ios_share_rounded,
          tooltip: '导出待办',
          onPressed: state == null
              ? null
              : () => _exportSelectedTodos(context, ref, state),
        ),
      ),
      body: calendar.when(
        loading: () => const PageSkeleton(),
        error: (error, _) => MainTabContent(
          child: NutriInlineAlert(
            title: '日历暂不可用',
            message: error.toString(),
            variant: NutriBadgeVariant.destructive,
          ),
        ),
        data: (state) => _CalendarContent(state: state),
      ),
    );
  }

  Future<void> _exportSelectedTodos(
    BuildContext context,
    WidgetRef ref,
    CalendarState state,
  ) async {
    final todos = state.selectedTodos;
    if (todos.isEmpty) {
      NutriToast.show(
        context,
        '当天没有待办可导出。',
        variant: NutriToastVariant.info,
        id: 'calendar-export-empty',
      );
      return;
    }

    try {
      await ref
          .read(calendarExportServiceProvider)
          .exportTodos(
            todos: todos,
            date: state.selectedDate,
            pet: state.selectedPet,
          );
      if (context.mounted) {
        NutriToast.show(
          context,
          '已发送到系统日历。',
          variant: NutriToastVariant.success,
          id: 'calendar-export-success',
        );
      }
    } catch (_) {
      if (context.mounted) {
        NutriToast.show(
          context,
          '系统日历暂不可用，请手动记录这些待办。',
          variant: NutriToastVariant.info,
          id: 'calendar-export-fallback',
        );
      }
    }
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
          _CalendarMonthCard(state: state),
          const SizedBox(height: NutriPawSpacing.lg),
          _SelectedDatePanel(state: state),
        ],
      ),
    );
  }
}

class _CalendarMonthCard extends ConsumerWidget {
  const _CalendarMonthCard({required this.state});

  final CalendarState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _formatMonthTitle(state.focusedMonth),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              NutriButton(
                size: NutriButtonSize.small,
                variant: NutriButtonVariant.outline,
                onPressed: () =>
                    ref.read(calendarViewModelProvider.notifier).goToday(),
                child: const Text('今'),
              ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          TableCalendar<_CalendarMarker>(
            firstDay: DateTime(2020),
            lastDay: DateTime(2035, 12, 31),
            focusedDay: state.focusedMonth,
            selectedDayPredicate: (day) => isSameDay(day, state.selectedDate),
            eventLoader: _markersFor,
            calendarFormat: CalendarFormat.month,
            availableCalendarFormats: const {CalendarFormat.month: '月'},
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerVisible: false,
            daysOfWeekHeight: 28,
            rowHeight: 44,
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
              defaultTextStyle: theme.textTheme.bodyMedium ?? const TextStyle(),
              weekendTextStyle: theme.textTheme.bodyMedium ?? const TextStyle(),
              selectedTextStyle:
                  theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ) ??
                  const TextStyle(color: Colors.white),
              todayTextStyle:
                  theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: NutriPawColors.textMainFor(theme.brightness),
                  ) ??
                  const TextStyle(fontWeight: FontWeight.bold),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle:
                  theme.textTheme.labelSmall?.copyWith(
                    color: NutriPawColors.textMutedFor(theme.brightness),
                    fontWeight: FontWeight.w800,
                  ) ??
                  const TextStyle(),
              weekendStyle:
                  theme.textTheme.labelSmall?.copyWith(
                    color: NutriPawColors.textMutedFor(theme.brightness),
                    fontWeight: FontWeight.w800,
                  ) ??
                  const TextStyle(),
            ),
            onDaySelected: (selectedDay, _) {
              ref
                  .read(calendarViewModelProvider.notifier)
                  .selectDate(selectedDay);
            },
            onPageChanged: (focusedDay) {
              ref
                  .read(calendarViewModelProvider.notifier)
                  .selectMonth(focusedDay);
            },
            calendarBuilders: CalendarBuilders<_CalendarMarker>(
              dowBuilder: (context, day) => Center(
                child: Text(
                  _weekdayLabel(day),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: NutriPawColors.textMutedFor(theme.brightness),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              markerBuilder: (context, day, markers) {
                if (markers.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Positioned(
                  bottom: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (markers.contains(_CalendarMarker.plan))
                        const _MarkerDot(color: NutriPawColors.primary),
                      if (markers.contains(_CalendarMarker.todo)) ...[
                        const SizedBox(width: 3),
                        const _MarkerDot(color: NutriPawColors.info),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          const Wrap(
            spacing: NutriPawSpacing.md,
            runSpacing: NutriPawSpacing.sm,
            children: [
              _LegendItem(color: NutriPawColors.primary, label: '饮食计划'),
              _LegendItem(color: NutriPawColors.info, label: '待办'),
              _LegendItem(color: NutriPawColors.secondary, label: '今天'),
            ],
          ),
        ],
      ),
    );
  }

  List<_CalendarMarker> _markersFor(DateTime day) {
    final markers = <_CalendarMarker>[];
    final entry = state.entryForDate(day);
    if (entry?.hasPlan == true) {
      markers.add(_CalendarMarker.plan);
    }
    if (state.hasTodoOnDate(day)) {
      markers.add(_CalendarMarker.todo);
    }
    return markers;
  }
}

class _SelectedDatePanel extends StatelessWidget {
  const _SelectedDatePanel({required this.state});

  final CalendarState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SectionHeader(
                title: _formatSelectedDate(state.selectedDate),
                subtitle: '查看计划与待办',
              ),
            ),
            if (state.selectedDateIsFuture)
              const NutriBadge(label: '仅查看', variant: NutriBadgeVariant.info),
          ],
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        if (state.petPlanGroups.isEmpty)
          EmptyStateCard(
            icon: Icons.restaurant_menu_rounded,
            title: '当天暂无饮食计划',
            message: '选择有计划标记的日期，或前往智能规划生成新的饮食计划。',
          )
        else
          for (final group in state.petPlanGroups) ...[
            _PlanGroupCard(group: group, dateKey: state.selectedDateKey),
            const SizedBox(height: NutriPawSpacing.sm),
          ],
        const SizedBox(height: NutriPawSpacing.lg),
        _TodoPanel(state: state),
      ],
    );
  }
}

class _PlanGroupCard extends StatelessWidget {
  const _PlanGroupCard({required this.group, required this.dateKey});

  final CalendarPetPlanGroup group;
  final String dateKey;

  @override
  Widget build(BuildContext context) {
    final percent = (group.progress * 100).round();
    return NutriDisclosure(
      title: group.pet.name,
      subtitle: '${group.completedMeals}/${group.totalMeals} 已完成 · $percent%',
      leading: NutriPetAvatar(
        name: group.pet.name,
        icon: _petTypeIcon(group.pet.type),
        size: 42,
      ),
      initiallyExpanded: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NutriProgressBar(value: group.progress),
          const SizedBox(height: NutriPawSpacing.md),
          NutriButton(
            variant: NutriButtonVariant.outline,
            icon: Icons.arrow_forward_rounded,
            onPressed: () => context.go('/dashboard/daily?date=$dateKey'),
            child: const Text('查看详情'),
          ),
        ],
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
          title: '待办',
          subtitle: formatDisplayDate(state.selectedDate),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NutriIconButton(
                icon: Icons.dashboard_rounded,
                tooltip: '每日详情',
                onPressed: () => context.go(
                  '/dashboard/daily?date=${state.selectedDateKey}',
                ),
              ),
              const SizedBox(width: NutriPawSpacing.xs),
              NutriButton(
                size: NutriButtonSize.small,
                icon: Icons.add_rounded,
                onPressed: () => _openTodoSheet(context, ref),
                child: const Text('新增'),
              ),
            ],
          ),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        if (todos.isEmpty)
          EmptyStateCard(
            icon: Icons.event_available_rounded,
            title: '当天没有待办',
            message: '添加喂食、健康、护理或采购提醒。',
            action: NutriButton(
              icon: Icons.add_rounded,
              onPressed: () => _openTodoSheet(context, ref),
              child: const Text('新建待办'),
            ),
          )
        else
          for (final todo in todos) ...[
            NutriListRow(
              title: todo.title,
              subtitle: [
                if (!todo.isAllDay && todo.dueTime != null) todo.dueTime!,
                _categoryLabel(todo.category),
                _priorityLabel(todo.priority),
                if (todo.petName?.isNotEmpty == true) todo.petName!,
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
                          value == true ? '待办已完成。' : '待办已重新打开。',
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
                        label: '编辑',
                        icon: Icons.edit_rounded,
                        onSelected: () =>
                            _openTodoSheet(context, ref, todo: todo),
                      ),
                      NutriActionItem(
                        label: '删除',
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
      title: '删除待办？',
      message: '这会从选中日期移除「${todo.title}」。',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    await ref.read(calendarViewModelProvider.notifier).deleteTodo(todo.id);
    if (context.mounted) {
      NutriToast.show(
        context,
        '待办已删除。',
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
        todo == null ? '待办已创建。' : '待办已更新。',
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
      child: const SizedBox.square(dimension: 7),
    );
  }
}

class _ChoiceOption {
  const _ChoiceOption(this.value, this.label, this.icon);

  final String value;
  final String label;
  final IconData icon;
}

enum _CalendarMarker { plan, todo }

String _headerSubtitle(CalendarState state) {
  final count = state.pets.where((pet) => pet.hasPlan).length;
  if (count <= 0) {
    return '点击日期管理待办';
  }
  return '$count 只宠物有饮食计划';
}

String _formatMonthTitle(DateTime value) {
  return '${value.year}年${value.month}月';
}

String _formatSelectedDate(DateTime value) {
  const weekLabels = ['一', '二', '三', '四', '五', '六', '日'];
  return '${value.month}月${value.day}日 · 周${weekLabels[value.weekday - 1]}';
}

String _weekdayLabel(DateTime value) {
  const labels = ['一', '二', '三', '四', '五', '六', '日'];
  return '周${labels[value.weekday - 1]}';
}

String _categoryLabel(String value) {
  return switch (value) {
    'feeding' => '喂食',
    'health' => '健康',
    'grooming' => '护理',
    'shopping' => '采购',
    _ => '其他',
  };
}

String _priorityLabel(String value) {
  return switch (value) {
    'low' => '低优先级',
    'high' => '高优先级',
    _ => '中优先级',
  };
}

IconData _petTypeIcon(String type) {
  return switch (type.toLowerCase()) {
    'cat' => Icons.cruelty_free_rounded,
    'dog' => Icons.pets_rounded,
    _ => Icons.pets_rounded,
  };
}
