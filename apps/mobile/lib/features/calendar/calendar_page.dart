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
    final draft = await showNutriSheet<TodoDraft>(
      context: context,
      title: todo == null ? 'New todo' : 'Edit todo',
      builder: (context) => _TodoForm(
        initial: todo,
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
    this.selectedPetId,
    this.initial,
  });

  final DateTime selectedDate;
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
  late String _category = widget.initial?.category ?? 'feeding';
  late String _priority = widget.initial?.priority ?? 'medium';

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NutriTextField(
          controller: _title,
          label: 'Title',
          hintText: 'Vaccination reminder',
          required: true,
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriTextarea(
          controller: _description,
          label: 'Notes',
          hintText: 'Optional care details',
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriSelect<String>(
          label: 'Category',
          value: _category,
          options: const [
            NutriSelectOption(value: 'feeding', label: 'Feeding'),
            NutriSelectOption(value: 'health', label: 'Health'),
            NutriSelectOption(value: 'grooming', label: 'Grooming'),
            NutriSelectOption(value: 'shopping', label: 'Shopping'),
            NutriSelectOption(value: 'other', label: 'Other'),
          ],
          onChanged: (value) => setState(() => _category = value ?? _category),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriSelect<String>(
          label: 'Priority',
          value: _priority,
          options: const [
            NutriSelectOption(value: 'low', label: 'Low'),
            NutriSelectOption(value: 'medium', label: 'Medium'),
            NutriSelectOption(value: 'high', label: 'High'),
          ],
          onChanged: (value) => setState(() => _priority = value ?? _priority),
        ),
        const SizedBox(height: NutriPawSpacing.lg),
        NutriButton(
          fullWidth: true,
          icon: Icons.check_rounded,
          onPressed: () {
            final title = _title.text.trim();
            if (title.isEmpty) {
              return;
            }
            Navigator.of(context).pop(
              TodoDraft(
                title: title,
                description: _description.text.trim().isEmpty
                    ? null
                    : _description.text.trim(),
                petId: widget.selectedPetId,
                dueDate:
                    widget.initial?.dueDate ??
                    formatApiDate(widget.selectedDate),
                priority: _priority,
                category: _category,
              ),
            );
          },
          child: const Text('Save todo'),
        ),
      ],
    );
  }
}
