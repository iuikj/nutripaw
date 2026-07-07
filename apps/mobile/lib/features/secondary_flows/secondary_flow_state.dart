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
    this.avatar,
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
  final AvatarUploadFile? avatar;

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
    AvatarUploadFile? avatar,
    bool clearAvatar = false,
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
      avatar: clearAvatar ? null : avatar ?? this.avatar,
    );
  }

  PetDraft toPetDraft() {
    return PetDraft(
      name: name.trim(),
      type: species,
      breed: breed.trim().isEmpty ? null : breed.trim(),
      age: ageMonths,
      weight: weightKg,
      gender: gender,
      healthStatus: healthIssues.isEmpty ? null : healthIssues.join(', '),
      specialRequirements: notes.trim().isEmpty ? null : notes.trim(),
      allergens: allergens,
      healthIssues: healthIssues,
    );
  }
}

class ProfileEditDraft {
  const ProfileEditDraft({
    required this.displayName,
    required this.email,
    this.phone = '',
    this.avatar,
  });

  final String displayName;
  final String email;
  final String phone;
  final AvatarUploadFile? avatar;

  ProfileEditDraft copyWith({
    String? displayName,
    String? email,
    String? phone,
    AvatarUploadFile? avatar,
    bool clearAvatar = false,
  }) {
    return ProfileEditDraft(
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: clearAvatar ? null : avatar ?? this.avatar,
    );
  }

  ProfileDraft toProfileDraft() {
    return ProfileDraft(
      nickname: displayName.trim(),
      phone: phone.trim().isEmpty ? null : phone.trim(),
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
    this.avatar,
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
  final AvatarUploadFile? avatar;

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
    AvatarUploadFile? avatar,
    bool clearAvatar = false,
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
      avatar: clearAvatar ? null : avatar ?? this.avatar,
    );
  }

  PetDraft toPetDraft() {
    return PetDraft(
      name: name.trim(),
      type: species,
      breed: breed.trim().isEmpty ? null : breed.trim(),
      age: ageMonths,
      weight: weightKg,
      gender: gender,
      healthStatus: healthIssues.isEmpty ? null : healthIssues.join(', '),
      specialRequirements: notes.trim().isEmpty ? null : notes.trim(),
      allergens: allergens,
      healthIssues: healthIssues,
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
    this.selectedPetId,
    this.weightRangeDays = 90,
    this.isLoading = false,
    this.isPreview = false,
    this.isSaving = false,
    this.errorMessage,
    this.avatarStatus,
  });

  factory SecondaryFlowState.loading() {
    return SecondaryFlowState(
      user: const AppUser(id: 'loading', username: 'NutriPaw', email: ''),
      pets: const [],
      profileDraft: const ProfileEditDraft(displayName: '', email: ''),
      petDrafts: const {},
      onboardingDraft: const OnboardingDraft(),
      weightRecords: const [],
      meals: const [],
      todos: const [],
      plan: demoPlanDetail(),
      selectedDate: DateTime.now(),
      isLoading: true,
    );
  }

  factory SecondaryFlowState.demo({bool isPreview = true}) {
    final user = demoUser();
    final pets = demoPets();
    final today = DateTime.now();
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
      weightRecords: const [],
      meals: demoMeals(),
      todos: demoTodos(today),
      plan: demoPlanDetail(),
      selectedDate: today,
      selectedPetId: pets.first.id,
      isPreview: isPreview,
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
  final String? selectedPetId;
  final int weightRangeDays;
  final bool isLoading;
  final bool isPreview;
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

  Pet get selectedPet {
    if (pets.isEmpty) {
      return const Pet(id: '', name: '宠物', type: 'dog');
    }
    for (final pet in pets) {
      if (pet.id == selectedPetId) {
        return pet;
      }
    }
    return pets.first;
  }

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
    String? selectedPetId,
    int? weightRangeDays,
    bool? isLoading,
    bool? isPreview,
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
      selectedPetId: selectedPetId ?? this.selectedPetId,
      weightRangeDays: weightRangeDays ?? this.weightRangeDays,
      isLoading: isLoading ?? this.isLoading,
      isPreview: isPreview ?? this.isPreview,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      avatarStatus: clearAvatarStatus
          ? null
          : avatarStatus ?? this.avatarStatus,
    );
  }
}
