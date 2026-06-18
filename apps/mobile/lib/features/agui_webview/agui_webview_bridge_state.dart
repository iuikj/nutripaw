import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_api/mobile_api.dart';

const aguiPendingPayloadStorageKey = 'pending_agui_plan_payload';
const aguiBridgeJavaScriptChannel = 'NutriPawBridge';

final aguiWebViewBridgeProvider =
    NotifierProvider<AguiWebViewBridgeController, AguiWebViewBridgeState>(
      AguiWebViewBridgeController.new,
    );

class AguiWebViewBridgeState {
  const AguiWebViewBridgeState({
    this.pendingHandoff,
    this.confirmedPlanId,
    this.errorMessage,
  });

  final AguiWebViewHandoff? pendingHandoff;
  final String? confirmedPlanId;
  final String? errorMessage;

  AguiWebViewBridgeState copyWith({
    AguiWebViewHandoff? pendingHandoff,
    String? confirmedPlanId,
    String? errorMessage,
    bool clearPending = false,
    bool clearConfirmedPlan = false,
    bool clearError = false,
  }) {
    return AguiWebViewBridgeState(
      pendingHandoff: clearPending
          ? null
          : pendingHandoff ?? this.pendingHandoff,
      confirmedPlanId: clearConfirmedPlan
          ? null
          : confirmedPlanId ?? this.confirmedPlanId,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class AguiWebViewBridgeController extends Notifier<AguiWebViewBridgeState> {
  @override
  AguiWebViewBridgeState build() => const AguiWebViewBridgeState();

  void prepare(AguiWebViewHandoff handoff) {
    state = AguiWebViewBridgeState(pendingHandoff: handoff);
  }

  void markCompleted(String planId) {
    state = state.copyWith(
      confirmedPlanId: planId,
      clearPending: true,
      clearError: true,
    );
  }

  void markFailed(String message) {
    state = state.copyWith(errorMessage: message);
  }

  void clear() {
    state = const AguiWebViewBridgeState();
  }
}

class AguiWebViewHandoff {
  AguiWebViewHandoff({
    required this.petId,
    required this.petName,
    required this.petType,
    required this.petAge,
    required this.petWeight,
    required this.specialRequirements,
    this.petBreed,
    this.healthStatus,
    List<String> allergens = const [],
    List<String> healthIssues = const [],
  }) : allergens = List.unmodifiable(allergens),
       healthIssues = List.unmodifiable(healthIssues);

  factory AguiWebViewHandoff.fromPet({
    required Pet pet,
    required String specialRequirements,
  }) {
    final trimmedRequirements = specialRequirements.trim();
    final petRequirements = _blankToNull(pet.specialRequirements);
    return AguiWebViewHandoff(
      petId: pet.id,
      petName: pet.name,
      petType: pet.type,
      petBreed: _blankToNull(pet.breed),
      petAge: pet.age,
      petWeight: pet.weight,
      healthStatus: _blankToNull(pet.healthStatus),
      specialRequirements: trimmedRequirements.isNotEmpty
          ? trimmedRequirements
          : petRequirements,
      allergens: pet.allergens,
      healthIssues: pet.healthIssues,
    );
  }

  final String petId;
  final String petName;
  final String petType;
  final String? petBreed;
  final int petAge;
  final double petWeight;
  final String? healthStatus;
  final String? specialRequirements;
  final List<String> allergens;
  final List<String> healthIssues;

  Map<String, Object?> toJson() {
    return {
      'pet_information': {
        'pet_type': petType,
        'pet_breed': petBreed,
        'pet_age': petAge,
        'pet_weight': petWeight,
        'health_status': healthStatus,
        'special_requirements': specialRequirements ?? '',
        'allergens': allergens,
        'health_issues': healthIssues,
      },
      'pet_id': petId,
      'pet_name': petName,
      'special_requirements': specialRequirements ?? '',
    };
  }

  String toSessionStorageValue() => jsonEncode(toJson());
}

String? _blankToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
