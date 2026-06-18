import 'package:mobile_api/mobile_api.dart';

class HomeState {
  const HomeState({
    required this.pets,
    required this.selectedPetId,
    required this.selectedDate,
    required this.calendarDays,
    required this.meals,
    required this.nutritionSummary,
    this.latestWeight,
    this.errorMessage,
    this.isMutating = false,
  });

  final List<Pet> pets;
  final String? selectedPetId;
  final DateTime selectedDate;
  final List<CalendarDayEntry> calendarDays;
  final List<Meal> meals;
  final NutritionSummary nutritionSummary;
  final WeightRecord? latestWeight;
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

  HomeState copyWith({
    List<Pet>? pets,
    String? selectedPetId,
    DateTime? selectedDate,
    List<CalendarDayEntry>? calendarDays,
    List<Meal>? meals,
    NutritionSummary? nutritionSummary,
    WeightRecord? latestWeight,
    String? errorMessage,
    bool? isMutating,
  }) {
    return HomeState(
      pets: pets ?? this.pets,
      selectedPetId: selectedPetId ?? this.selectedPetId,
      selectedDate: selectedDate ?? this.selectedDate,
      calendarDays: calendarDays ?? this.calendarDays,
      meals: meals ?? this.meals,
      nutritionSummary: nutritionSummary ?? this.nutritionSummary,
      latestWeight: latestWeight ?? this.latestWeight,
      errorMessage: errorMessage,
      isMutating: isMutating ?? this.isMutating,
    );
  }
}
