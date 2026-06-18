import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_api/mobile_api.dart';

import '../../app_providers.dart';
import '../../auth/auth_controller.dart';
import '../main_tabs/main_tab_demo_data.dart';
import 'profile_state.dart';

final profileViewModelProvider =
    AsyncNotifierProvider<ProfileViewModel, ProfileState>(ProfileViewModel.new);

class ProfileViewModel extends AsyncNotifier<ProfileState> {
  @override
  Future<ProfileState> build() async {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      return ProfileState(user: demoUser(), pets: demoPets());
    }
    try {
      final api = ref.read(apiClientProvider);
      final results = await Future.wait<dynamic>([api.getMe(), api.listPets()]);
      return ProfileState(
        user: results[0] as AppUser,
        pets: results[1] as List<Pet>,
      );
    } catch (_) {
      return ProfileState(
        user: demoUser(),
        pets: demoPets(),
        errorMessage:
            'Showing profile preview while the mobile API is unavailable.',
      );
    }
  }

  void toggleTheme(bool value) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(current.copyWith(darkMode: value));
  }

  Future<void> deletePet(String petId) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final nextPets = current.pets.where((pet) => pet.id != petId).toList();
    state = AsyncData(current.copyWith(pets: nextPets, isMutating: true));
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(current.copyWith(pets: nextPets, isMutating: false));
      return;
    }
    try {
      await ref.read(apiClientProvider).deletePet(petId);
      state = AsyncData(current.copyWith(pets: nextPets, isMutating: false));
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          pets: nextPets,
          isMutating: false,
          errorMessage: 'Pet removed locally for this preview session.',
        ),
      );
    }
  }
}
