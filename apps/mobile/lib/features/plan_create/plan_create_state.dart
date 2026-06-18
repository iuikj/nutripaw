import 'package:mobile_api/mobile_api.dart';

class CreatePlanState {
  const CreatePlanState({
    required this.pets,
    required this.selectedPetId,
    this.specialRequirements = '',
    this.errorMessage,
    this.isPreparing = false,
  });

  final List<Pet> pets;
  final String? selectedPetId;
  final String specialRequirements;
  final String? errorMessage;
  final bool isPreparing;

  Pet? get selectedPet {
    for (final pet in pets) {
      if (pet.id == selectedPetId) {
        return pet;
      }
    }
    return pets.isEmpty ? null : pets.first;
  }

  CreatePlanState copyWith({
    List<Pet>? pets,
    String? selectedPetId,
    String? specialRequirements,
    String? errorMessage,
    bool? isPreparing,
  }) {
    return CreatePlanState(
      pets: pets ?? this.pets,
      selectedPetId: selectedPetId ?? this.selectedPetId,
      specialRequirements: specialRequirements ?? this.specialRequirements,
      errorMessage: errorMessage,
      isPreparing: isPreparing ?? this.isPreparing,
    );
  }
}
