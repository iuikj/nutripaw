import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import 'secondary_flow_state.dart';

final secondaryFlowViewModelProvider =
    NotifierProvider<SecondaryFlowViewModel, SecondaryFlowState>(
      SecondaryFlowViewModel.new,
    );

class SecondaryFlowViewModel extends Notifier<SecondaryFlowState> {
  @override
  SecondaryFlowState build() => SecondaryFlowState.demo();

  void setOnboardingReferrer(String referrer) {
    state = state.copyWith(
      onboardingDraft: state.onboardingDraft.copyWith(referrer: referrer),
    );
  }

  void updateOnboarding(OnboardingDraft draft) {
    state = state.copyWith(onboardingDraft: draft, clearError: true);
  }

  bool completeOnboarding() {
    final draft = state.onboardingDraft;
    if (draft.name.trim().isEmpty) {
      state = state.copyWith(errorMessage: 'Pet name is required.');
      return false;
    }
    final pet = Pet(
      id: 'pet-${DateTime.now().millisecondsSinceEpoch}',
      name: draft.name.trim(),
      type: draft.species,
      breed: draft.breed.trim().isEmpty ? null : draft.breed.trim(),
      age: draft.ageMonths,
      weight: draft.weightKg,
      gender: draft.gender,
      healthStatus: draft.healthIssues.isEmpty
          ? 'New profile'
          : draft.healthIssues.join(', '),
      specialRequirements: draft.notes.trim().isEmpty
          ? null
          : draft.notes.trim(),
      allergens: draft.allergens,
      healthIssues: draft.healthIssues,
    );
    state = state.copyWith(
      pets: [...state.pets, pet],
      petDrafts: {...state.petDrafts, pet.id: PetEditDraft.fromPet(pet)},
      onboardingDraft: const OnboardingDraft(),
      clearError: true,
    );
    return true;
  }

  void updateProfile(ProfileEditDraft draft) {
    state = state.copyWith(profileDraft: draft, clearError: true);
  }

  Future<bool> saveProfile() async {
    final draft = state.profileDraft;
    if (draft.displayName.trim().isEmpty) {
      state = state.copyWith(errorMessage: 'Display name is required.');
      return false;
    }
    if (!draft.email.contains('@')) {
      state = state.copyWith(errorMessage: 'Email format looks invalid.');
      return false;
    }
    state = state.copyWith(isSaving: true, clearError: true);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    state = state.copyWith(
      user: AppUser(
        id: state.user.id,
        username: state.user.username,
        email: draft.email.trim(),
        nickname: draft.displayName.trim(),
        avatarUrl: state.user.avatarUrl,
        isPro: state.user.isPro,
      ),
      isSaving: false,
      avatarStatus: 'Profile saved locally.',
    );
    return true;
  }

  void updatePetDraft(String petId, PetEditDraft draft) {
    state = state.copyWith(
      petDrafts: {...state.petDrafts, petId: draft},
      clearError: true,
    );
  }

  Future<bool> savePet(String petId) async {
    final draft = state.petDrafts[petId];
    if (draft == null) {
      state = state.copyWith(errorMessage: 'Pet profile was not found.');
      return false;
    }
    if (draft.name.trim().isEmpty) {
      state = state.copyWith(errorMessage: 'Pet name is required.');
      return false;
    }
    if (draft.weightKg <= 0) {
      state = state.copyWith(errorMessage: 'Weight must be greater than zero.');
      return false;
    }
    state = state.copyWith(isSaving: true, clearError: true);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    state = state.copyWith(
      pets: [
        for (final pet in state.pets)
          if (pet.id == petId)
            Pet(
              id: pet.id,
              name: draft.name.trim(),
              type: draft.species,
              breed: draft.breed.trim().isEmpty ? null : draft.breed.trim(),
              age: draft.ageMonths,
              weight: draft.weightKg,
              gender: draft.gender,
              avatarUrl: pet.avatarUrl,
              healthStatus: pet.healthStatus,
              specialRequirements: draft.notes.trim().isEmpty
                  ? null
                  : draft.notes.trim(),
              allergens: draft.allergens,
              healthIssues: draft.healthIssues,
              hasPlan: pet.hasPlan,
              isActive: pet.isActive,
            )
          else
            pet,
      ],
      isSaving: false,
    );
    return true;
  }

  void deletePet(String petId) {
    final petDrafts = {...state.petDrafts}..remove(petId);
    state = state.copyWith(
      pets: state.pets.where((pet) => pet.id != petId).toList(),
      petDrafts: petDrafts,
    );
  }

  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void toggleMeal(String mealId, bool completed) {
    state = state.copyWith(
      meals: [
        for (final meal in state.meals)
          meal.id == mealId ? meal.copyWith(isCompleted: completed) : meal,
      ],
    );
  }

  void addWeightRecord(String petId, NutriWeightRecordData data) {
    final record = WeightRecord(
      id: 'weight-${DateTime.now().millisecondsSinceEpoch}',
      petId: petId,
      weight: data.weightKg,
      recordedDate: formatApiDate(data.date),
      notes: data.note,
    );
    state = state.copyWith(weightRecords: [record, ...state.weightRecords]);
  }

  void deleteWeightRecord(String recordId) {
    state = state.copyWith(
      weightRecords: state.weightRecords
          .where((record) => record.id != recordId)
          .toList(),
    );
  }

  Future<void> pickAvatar(ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 82,
      );
      state = state.copyWith(
        avatarStatus: image == null
            ? 'Avatar selection cancelled.'
            : 'Avatar selected: ${image.name}',
      );
    } catch (_) {
      state = state.copyWith(
        avatarStatus: 'Avatar picker is unavailable in this environment.',
      );
    }
  }
}
