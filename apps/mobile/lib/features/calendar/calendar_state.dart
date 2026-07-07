import 'package:mobile_api/mobile_api.dart';

class CalendarState {
  const CalendarState({
    required this.pets,
    required this.selectedPetId,
    required this.logicalToday,
    required this.focusedMonth,
    required this.selectedDate,
    required this.calendarDays,
    required this.todos,
    this.errorMessage,
    this.isMutating = false,
  });

  final List<Pet> pets;
  final String? selectedPetId;
  final DateTime logicalToday;
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final List<CalendarDayEntry> calendarDays;
  final List<TodoItem> todos;
  final String? errorMessage;
  final bool isMutating;

  Pet? get selectedPet {
    for (final pet in pets) {
      if (pet.id == selectedPetId) {
        return pet;
      }
    }
    return pets.isEmpty ? null : pets.first;
  }

  String get selectedDateKey => formatApiDate(selectedDate);

  CalendarDayEntry? get selectedDayEntry => entryForDate(selectedDate);

  bool get selectedDateIsFuture {
    final current = DateTime(
      logicalToday.year,
      logicalToday.month,
      logicalToday.day,
    );
    final selected = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    return selected.isAfter(current);
  }

  List<TodoItem> get selectedTodos {
    return todosForDate(selectedDate);
  }

  List<TodoItem> todosForDate(DateTime date) {
    final dateKey = formatApiDate(date);
    return todos.where((todo) => todo.dueDate == dateKey).toList();
  }

  bool hasTodoOnDate(DateTime date) {
    return todosForDate(date).isNotEmpty;
  }

  CalendarDayEntry? entryForDate(DateTime date) {
    final dateKey = formatApiDate(date);
    for (final entry in calendarDays) {
      if (entry.date == dateKey) {
        return entry;
      }
    }
    return null;
  }

  List<CalendarPetPlanGroup> get petPlanGroups {
    final entry = selectedDayEntry;
    if (entry == null || !entry.hasPlan) {
      return const [];
    }
    final planPets = pets.where((pet) => pet.hasPlan).toList();
    final visiblePets = planPets.isEmpty
        ? [if (selectedPet != null) selectedPet!]
        : planPets;
    return [
      for (final pet in visiblePets)
        CalendarPetPlanGroup(
          pet: pet,
          totalMeals: entry.totalMeals,
          completedMeals: entry.completedMeals,
          progress: entry.completionRate,
        ),
    ];
  }

  CalendarState copyWith({
    List<Pet>? pets,
    String? selectedPetId,
    DateTime? logicalToday,
    DateTime? focusedMonth,
    DateTime? selectedDate,
    List<CalendarDayEntry>? calendarDays,
    List<TodoItem>? todos,
    String? errorMessage,
    bool? isMutating,
  }) {
    return CalendarState(
      pets: pets ?? this.pets,
      selectedPetId: selectedPetId ?? this.selectedPetId,
      logicalToday: logicalToday ?? this.logicalToday,
      focusedMonth: focusedMonth ?? this.focusedMonth,
      selectedDate: selectedDate ?? this.selectedDate,
      calendarDays: calendarDays ?? this.calendarDays,
      todos: todos ?? this.todos,
      errorMessage: errorMessage,
      isMutating: isMutating ?? this.isMutating,
    );
  }
}

class CalendarPetPlanGroup {
  const CalendarPetPlanGroup({
    required this.pet,
    required this.totalMeals,
    required this.completedMeals,
    required this.progress,
  });

  final Pet pet;
  final int totalMeals;
  final int completedMeals;
  final double progress;
}
