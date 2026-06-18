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

  String? get pendingPlanTaskId {
    return _preferences.getString(_Keys.pendingPlanTaskId);
  }

  int? get pendingPlanStartedAt {
    return _preferences.getInt(_Keys.pendingPlanStartedAt);
  }

  Future<void> setPendingPlanTask({
    required String taskId,
    required int startedAt,
  }) async {
    await _preferences.setString(_Keys.pendingPlanTaskId, taskId);
    await _preferences.setInt(_Keys.pendingPlanStartedAt, startedAt);
  }

  Future<void> clearPendingPlanTask() async {
    await _preferences.remove(_Keys.pendingPlanTaskId);
    await _preferences.remove(_Keys.pendingPlanStartedAt);
  }
}

abstract final class _Keys {
  static const onboardingComplete = 'onboarding_complete';
  static const selectedPetId = 'selected_pet_id';
  static const pendingPlanTaskId = 'pending_plan_task_id';
  static const pendingPlanStartedAt = 'pending_plan_started_at';
}
