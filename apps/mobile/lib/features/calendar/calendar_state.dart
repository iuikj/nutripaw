import 'package:mobile_api/mobile_api.dart';

class CalendarState {
  const CalendarState({
    required this.pets,
    required this.selectedPetId,
    required this.focusedMonth,
    required this.selectedDate,
    required this.calendarDays,
    required this.todos,
    this.errorMessage,
    this.isMutating = false,
  });

  final List<Pet> pets;
  final String? selectedPetId;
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

  List<TodoItem> get selectedTodos {
    final date = formatApiDate(selectedDate);
    return todos.where((todo) => todo.dueDate == date).toList();
  }

  CalendarState copyWith({
    List<Pet>? pets,
    String? selectedPetId,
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
      focusedMonth: focusedMonth ?? this.focusedMonth,
      selectedDate: selectedDate ?? this.selectedDate,
      calendarDays: calendarDays ?? this.calendarDays,
      todos: todos ?? this.todos,
      errorMessage: errorMessage,
      isMutating: isMutating ?? this.isMutating,
    );
  }
}
