import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../auth/auth_controller.dart';
import '../main_tabs/main_tab_demo_data.dart';
import 'plan_create_state.dart';

final createPlanViewModelProvider =
    AsyncNotifierProvider<CreatePlanViewModel, CreatePlanState>(
      CreatePlanViewModel.new,
    );

class CreatePlanViewModel extends AsyncNotifier<CreatePlanState> {
  @override
  Future<CreatePlanState> build() async {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      return _preview();
    }
    try {
      final pets = await ref.read(apiClientProvider).listPets();
      return CreatePlanState(
        pets: pets,
        selectedPetId: pets.isEmpty ? null : pets.first.id,
      );
    } catch (_) {
      return _preview(
        errorMessage:
            'Showing plan setup preview while the mobile API is unavailable.',
      );
    }
  }

  void selectPet(String petId) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(current.copyWith(selectedPetId: petId));
  }

  void updateRequirements(String value) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(current.copyWith(specialRequirements: value));
  }

  Future<bool> prepareDetailedHandoff() async {
    final current = state.valueOrNull;
    final pet = current?.selectedPet;
    if (current == null || pet == null) {
      return false;
    }
    state = AsyncData(current.copyWith(isPreparing: true));
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      state = AsyncData(current.copyWith(isPreparing: false));
      return true;
    }
    try {
      await ref.read(apiClientProvider).getPet(pet.id);
      state = AsyncData(current.copyWith(isPreparing: false));
      return true;
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isPreparing: false,
          errorMessage: 'Could not hydrate pet details for AG-UI handoff.',
        ),
      );
      return false;
    }
  }

  CreatePlanState _preview({String? errorMessage}) {
    final pets = demoPets();
    return CreatePlanState(
      pets: pets,
      selectedPetId: pets.first.id,
      specialRequirements: 'Use gentle ingredients and avoid beef.',
      errorMessage: errorMessage,
    );
  }
}
