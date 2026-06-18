import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  const AppPreferences(this._preferences);

  final SharedPreferences _preferences;

  static Future<AppPreferences> create() async {
    return AppPreferences(await SharedPreferences.getInstance());
  }

  bool get onboardingComplete {
    return _preferences.getBool(_Keys.onboardingComplete) ?? false;
  }

  Future<void> setOnboardingComplete(bool value) {
    return _preferences.setBool(_Keys.onboardingComplete, value);
  }

  String? get selectedPetId {
    return _preferences.getString(_Keys.selectedPetId);
  }

  Future<void> setSelectedPetId(String? value) async {
    if (value == null || value.isEmpty) {
      await _preferences.remove(_Keys.selectedPetId);
      return;
    }
    await _preferences.setString(_Keys.selectedPetId, value);
  }
}

abstract final class _Keys {
  static const onboardingComplete = 'onboarding_complete';
  static const selectedPetId = 'selected_pet_id';
}
