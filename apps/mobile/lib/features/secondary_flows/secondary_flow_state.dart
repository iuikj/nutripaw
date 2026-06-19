import 'package:mobile_api/mobile_api.dart';

import '../main_tabs/main_tab_demo_data.dart';

class OnboardingDraft {
  const OnboardingDraft({
    this.referrer = '/profile',
    this.name = '',
    this.species = 'dog',
    this.breed = '',
    this.ageMonths = 12,
    this.weightKg = 12,
    this.gender = 'female',
    this.allergens = const [],
    this.healthIssues = const [],
    this.notes = '',
  });

  final String referrer;
  final String name;
  final String species;
  final String breed;
  final int ageMonths;
  final double weightKg;
  final String gender;
  final List<String> allergens;
  final List<String> healthIssues;
  final String notes;

  OnboardingDraft copyWith({
    String? referrer,
    String? name,
    String? species,
    String? breed,
    int? ageMonths,
    double? weightKg,
    String? gender,
    List<String>? allergens,
    List<String>? healthIssues,
    String? notes,
  }) {
    return OnboardingDraft(
      referrer: referrer ?? this.referrer,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      ageMonths: ageMonths ?? this.ageMonths,
      weightKg: weightKg ?? this.weightKg,
      gender: gender ?? this.gender,
      allergens: allergens ?? this.allergens,
      healthIssues: healthIssues ?? this.healthIssues,
      notes: notes ?? this.notes,
    );
  }
}

class ProfileEditDraft {
  const ProfileEditDraft({
    required this.displayName,
    required this.email,
    this.phone = '',
  });

  final String displayName;
  final String email;
  final String phone;

  ProfileEditDraft copyWith({
    String? displayName,
    String? email,
    String? phone,
  }) {
    return ProfileEditDraft(
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }
}

class PetEditDraft {
  const PetEditDraft({
    required this.id,
    required this.name,
    required this.species,
    this.breed = '',
    this.ageMonths = 0,
    this.weightKg = 0,
    this.gender = 'female',
    this.allergens = const [],
    this.healthIssues = const [],
    this.notes = '',
  });

  final String id;
  final String name;
  final String species;
  final String breed;
  final int ageMonths;
  final double weightKg;
  final String gender;
  final List<String> allergens;
  final List<String> healthIssues;
  final String notes;

  factory PetEditDraft.fromPet(Pet pet) {
    return PetEditDraft(
      id: pet.id,
      name: pet.name,
      species: pet.type,
      breed: pet.breed ?? '',
      ageMonths: pet.age,
      weightKg: pet.weight,
      gender: pet.gender ?? 'female',
      allergens: pet.allergens,
      healthIssues: pet.healthIssues,
      notes: pet.specialRequirements ?? '',
    );
  }

  PetEditDraft copyWith({
    String? name,
    String? species,
    String? breed,
    int? ageMonths,
    double? weightKg,
    String? gender,
    List<String>? allergens,
    List<String>? healthIssues,
    String? notes,
  }) {
    return PetEditDraft(
      id: id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      ageMonths: ageMonths ?? this.ageMonths,
      weightKg: weightKg ?? this.weightKg,
      gender: gender ?? this.gender,
      allergens: allergens ?? this.allergens,
      healthIssues: healthIssues ?? this.healthIssues,
      notes: notes ?? this.notes,
    );
  }
}

class SecondaryFlowState {
  SecondaryFlowState({
    required this.user,
    required this.pets,
    required this.profileDraft,
    required this.petDrafts,
    required this.onboardingDraft,
    required this.weightRecords,
    required this.meals,
    required this.todos,
    required this.plan,
    required this.selectedDate,
    this.isSaving = false,
    this.errorMessage,
    this.avatarStatus,
  });

  factory SecondaryFlowState.demo() {
    final user = demoUser();
    final pets = demoPets();
    final today = DateTime.now();
    final latest = demoLatestWeight();
    return SecondaryFlowState(
      user: user,
      pets: pets,
      profileDraft: ProfileEditDraft(
        displayName: user.displayName,
        email: user.email,
        phone: '+86 138 0000 0000',
      ),
      petDrafts: {for (final pet in pets) pet.id: PetEditDraft.fromPet(pet)},
      onboardingDraft: const OnboardingDraft(),
      weightRecords: [
        latest,
        WeightRecord(
          id: 'weight-2',
          petId: latest.petId,
          weight: 28.1,
          recordedDate: formatApiDate(today.subtract(const Duration(days: 9))),
          notes: 'After lighter dinner rotation.',
        ),
        WeightRecord(
          id: 'weight-3',
          petId: latest.petId,
          weight: 27.8,
          recordedDate: formatApiDate(today.subtract(const Duration(days: 16))),
        ),
      ],
      meals: demoMeals(),
      todos: demoTodos(today),
      plan: demoPlanDetail(),
      selectedDate: today,
    );
  }

  final AppUser user;
  final List<Pet> pets;
  final ProfileEditDraft profileDraft;
  final Map<String, PetEditDraft> petDrafts;
  final OnboardingDraft onboardingDraft;
  final List<WeightRecord> weightRecords;
  final List<Meal> meals;
  final List<TodoItem> todos;
  final DietPlanDetail plan;
  final DateTime selectedDate;
  final bool isSaving;
  final String? errorMessage;
  final String? avatarStatus;

  Pet? petById(String petId) {
    for (final pet in pets) {
      if (pet.id == petId) {
        return pet;
      }
    }
    return null;
  }

  Pet get selectedPet => pets.first;

  WeightRecord? latestWeightFor(String petId) {
    final records = weightRecords.where((record) => record.petId == petId);
    return records.isEmpty ? null : records.first;
  }

  SecondaryFlowState copyWith({
    AppUser? user,
    List<Pet>? pets,
    ProfileEditDraft? profileDraft,
    Map<String, PetEditDraft>? petDrafts,
    OnboardingDraft? onboardingDraft,
    List<WeightRecord>? weightRecords,
    List<Meal>? meals,
    List<TodoItem>? todos,
    DietPlanDetail? plan,
    DateTime? selectedDate,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
    String? avatarStatus,
    bool clearAvatarStatus = false,
  }) {
    return SecondaryFlowState(
      user: user ?? this.user,
      pets: pets ?? this.pets,
      profileDraft: profileDraft ?? this.profileDraft,
      petDrafts: petDrafts ?? this.petDrafts,
      onboardingDraft: onboardingDraft ?? this.onboardingDraft,
      weightRecords: weightRecords ?? this.weightRecords,
      meals: meals ?? this.meals,
      todos: todos ?? this.todos,
      plan: plan ?? this.plan,
      selectedDate: selectedDate ?? this.selectedDate,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      avatarStatus: clearAvatarStatus
          ? null
          : avatarStatus ?? this.avatarStatus,
    );
  }
}
