import 'package:mobile_api/mobile_api.dart';

class PlanSummaryState {
  const PlanSummaryState({
    required this.plan,
    this.planId,
    this.errorMessage,
    this.isConfirming = false,
    this.confirmed = false,
  });

  final String? planId;
  final DietPlanDetail plan;
  final String? errorMessage;
  final bool isConfirming;
  final bool confirmed;

  PlanSummaryState copyWith({
    String? planId,
    DietPlanDetail? plan,
    String? errorMessage,
    bool? isConfirming,
    bool? confirmed,
  }) {
    return PlanSummaryState(
      planId: planId ?? this.planId,
      plan: plan ?? this.plan,
      errorMessage: errorMessage,
      isConfirming: isConfirming ?? this.isConfirming,
      confirmed: confirmed ?? this.confirmed,
    );
  }
}
