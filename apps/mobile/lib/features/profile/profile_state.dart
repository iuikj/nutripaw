import 'package:mobile_api/mobile_api.dart';

class ProfileState {
  const ProfileState({
    required this.user,
    required this.pets,
    this.darkMode = false,
    this.errorMessage,
    this.isMutating = false,
  });

  final AppUser user;
  final List<Pet> pets;
  final bool darkMode;
  final String? errorMessage;
  final bool isMutating;

  ProfileState copyWith({
    AppUser? user,
    List<Pet>? pets,
    bool? darkMode,
    String? errorMessage,
    bool? isMutating,
  }) {
    return ProfileState(
      user: user ?? this.user,
      pets: pets ?? this.pets,
      darkMode: darkMode ?? this.darkMode,
      errorMessage: errorMessage,
      isMutating: isMutating ?? this.isMutating,
    );
  }
}
