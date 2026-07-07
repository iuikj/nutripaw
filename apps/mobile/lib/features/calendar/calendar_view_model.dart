import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_api/mobile_api.dart';

import '../../app_providers.dart';
import '../../auth/auth_controller.dart';
import '../../parity/parity_fixture.dart';
import '../main_tabs/main_tab_demo_data.dart';
import 'calendar_state.dart';

final calendarViewModelProvider =
    AsyncNotifierProvider<CalendarViewModel, CalendarState>(
      CalendarViewModel.new,
    );

class CalendarViewModel extends AsyncNotifier<CalendarState> {
  @override
  Future<CalendarState> build() async {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      return _preview();
    }

    try {
      final api = ref.read(apiClientProvider);
      final pets = await api.listPets();
      final selectedPet = pets.isEmpty ? null : pets.first;
      final today = appLogicalNow(ref);
      if (selectedPet == null) {
        return CalendarState(
          pets: pets,
          selectedPetId: null,
          logicalToday: today,
          focusedMonth: DateTime(today.year, today.month),
          selectedDate: today,
          calendarDays: const [],
          todos: const [],
        );
      }
      final month = await api.getMonthlyCalendar(
        selectedPet.id,
        year: today.year,
        month: today.month,
      );
      final todos = await api.getTodos(
        dateStart: formatApiDate(DateTime(today.year, today.month)),
        dateEnd: formatApiDate(DateTime(today.year, today.month + 1, 0)),
      );
      return CalendarState(
        pets: pets,
        selectedPetId: selectedPet.id,
        logicalToday: today,
        focusedMonth: DateTime(today.year, today.month),
        selectedDate: today,
        calendarDays: month.days,
        todos: todos,
      );
    } catch (_) {
      return _preview(
        errorMessage:
            'Showing preview calendar while the mobile API is unavailable.',
      );
    }
  }

  void selectDate(DateTime date) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(current.copyWith(selectedDate: _dateOnly(date)));
  }

  Future<void> goToday() async {
    final today = _dateOnly(readAppLogicalNow(ref));
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    if (current.focusedMonth.year != today.year ||
        current.focusedMonth.month != today.month) {
      await selectMonth(today);
    }
    final next = state.valueOrNull;
    if (next != null) {
      state = AsyncData(
        next.copyWith(
          selectedDate: today,
          focusedMonth: DateTime(today.year, today.month),
        ),
      );
    }
  }

  Future<void> selectMonth(DateTime month) async {
    final current = state.valueOrNull;
    final pet = current?.selectedPet;
    if (current == null) {
      return;
    }
    final focused = DateTime(month.year, month.month);
    final auth = ref.read(authControllerProvider);
    if (pet == null || !auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(
        current.copyWith(
          focusedMonth: focused,
          calendarDays: demoMonthlyCalendar(focused).days,
        ),
      );
      return;
    }
    state = AsyncData(
      current.copyWith(focusedMonth: focused, isMutating: true),
    );
    try {
      final api = ref.read(apiClientProvider);
      final calendar = await api.getMonthlyCalendar(
        pet.id,
        year: focused.year,
        month: focused.month,
      );
      final todos = await api.getTodos(
        dateStart: formatApiDate(focused),
        dateEnd: formatApiDate(DateTime(focused.year, focused.month + 1, 0)),
      );
      state = AsyncData(
        current.copyWith(
          focusedMonth: focused,
          calendarDays: calendar.days,
          todos: todos,
          isMutating: false,
        ),
      );
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          focusedMonth: focused,
          calendarDays: demoMonthlyCalendar(focused).days,
          isMutating: false,
          errorMessage: 'Calendar refresh failed. Preview data is shown.',
        ),
      );
    }
  }

  Future<void> saveTodo({String? todoId, required TodoDraft draft}) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final optimistic = TodoItem(
      id: todoId ?? 'local-${DateTime.now().millisecondsSinceEpoch}',
      title: draft.title,
      description: draft.description,
      petId: draft.petId,
      dueDate: draft.dueDate,
      dueTime: draft.dueTime,
      isAllDay: draft.isAllDay,
      priority: draft.priority,
      category: draft.category,
    );
    final nextTodos = [
      for (final todo in current.todos)
        if (todo.id == optimistic.id) optimistic else todo,
      if (todoId == null) optimistic,
    ];
    state = AsyncData(current.copyWith(todos: nextTodos, isMutating: true));
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(current.copyWith(todos: nextTodos, isMutating: false));
      return;
    }
    try {
      final api = ref.read(apiClientProvider);
      final saved = todoId == null
          ? await api.createTodo(draft)
          : await api.updateTodo(todoId, draft);
      state = AsyncData(
        current.copyWith(
          todos: [
            for (final todo in nextTodos)
              todo.id == optimistic.id ? saved : todo,
          ],
          isMutating: false,
        ),
      );
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          todos: nextTodos,
          isMutating: false,
          errorMessage: 'Todo saved locally for this preview session.',
        ),
      );
    }
  }

  Future<void> toggleTodo(TodoItem todo, bool completed) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final nextTodos = [
      for (final item in current.todos)
        item.id == todo.id ? item.copyWith(isCompleted: completed) : item,
    ];
    state = AsyncData(current.copyWith(todos: nextTodos, isMutating: true));
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(current.copyWith(todos: nextTodos, isMutating: false));
      return;
    }
    try {
      final api = ref.read(apiClientProvider);
      if (completed) {
        await api.completeTodo(todo.id);
      } else {
        await api.uncompleteTodo(todo.id);
      }
      state = AsyncData(current.copyWith(todos: nextTodos, isMutating: false));
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isMutating: false,
          errorMessage: 'Todo completion failed. Previous state was restored.',
        ),
      );
    }
  }

  Future<void> deleteTodo(String todoId) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final nextTodos = current.todos.where((todo) => todo.id != todoId).toList();
    state = AsyncData(current.copyWith(todos: nextTodos, isMutating: true));
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(current.copyWith(todos: nextTodos, isMutating: false));
      return;
    }
    try {
      await ref.read(apiClientProvider).deleteTodo(todoId);
      state = AsyncData(current.copyWith(todos: nextTodos, isMutating: false));
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isMutating: false,
          errorMessage: 'Delete failed. Previous state was restored.',
        ),
      );
    }
  }

  CalendarState _preview({String? errorMessage}) {
    final today = appLogicalNow(ref);
    final month = DateTime(today.year, today.month);
    final pets = demoPets();
    return CalendarState(
      pets: pets,
      selectedPetId: pets.first.id,
      logicalToday: today,
      focusedMonth: month,
      selectedDate: today,
      calendarDays: demoMonthlyCalendar(month).days,
      todos: demoTodos(today),
      errorMessage: errorMessage,
    );
  }

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }
}
