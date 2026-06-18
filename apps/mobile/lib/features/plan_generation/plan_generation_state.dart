import 'package:mobile_api/mobile_api.dart';

enum PlanGenerationStatus { idle, generating, completed, error }

class PlanGenerationStep {
  const PlanGenerationStep({required this.title, required this.description});

  final String title;
  final String description;
}

class PlanGenerationLog {
  const PlanGenerationLog({required this.time, required this.message});

  final DateTime time;
  final String message;
}

class WeekGenerationStatus {
  const WeekGenerationStatus({required this.status, required this.label});

  final String status;
  final String label;

  WeekGenerationStatus copyWith({String? status, String? label}) {
    return WeekGenerationStatus(
      status: status ?? this.status,
      label: label ?? this.label,
    );
  }
}

class LegacyPlanHandoff {
  const LegacyPlanHandoff({required this.pet, this.specialRequirements = ''});

  final Pet pet;
  final String specialRequirements;
}

class PlanGenerationState {
  const PlanGenerationState({
    this.status = PlanGenerationStatus.idle,
    this.progress = 0,
    this.currentStepIndex = 0,
    this.taskId,
    this.planId,
    this.errorMessage,
    this.currentNode,
    this.handoff,
    this.result,
    this.logs = const [],
    this.weekStatuses = initialWeekStatuses,
  });

  static const steps = [
    PlanGenerationStep(
      title: 'Research analysis',
      description: 'Analyzing pet nutrition needs and source material.',
    ),
    PlanGenerationStep(
      title: 'Recipe planning',
      description: 'Generating the four-week meal plan in parallel.',
    ),
    PlanGenerationStep(
      title: 'Report assembly',
      description: 'Structuring the final nutrition plan summary.',
    ),
  ];

  static const initialWeekStatuses = {
    1: WeekGenerationStatus(status: 'pending', label: 'Waiting'),
    2: WeekGenerationStatus(status: 'pending', label: 'Waiting'),
    3: WeekGenerationStatus(status: 'pending', label: 'Waiting'),
    4: WeekGenerationStatus(status: 'pending', label: 'Waiting'),
  };

  final PlanGenerationStatus status;
  final int progress;
  final int currentStepIndex;
  final String? taskId;
  final String? planId;
  final String? errorMessage;
  final String? currentNode;
  final LegacyPlanHandoff? handoff;
  final DietPlanDetail? result;
  final List<PlanGenerationLog> logs;
  final Map<int, WeekGenerationStatus> weekStatuses;

  PlanGenerationStep get currentStep => steps[currentStepIndex];
  bool get isGenerating => status == PlanGenerationStatus.generating;

  PlanGenerationState copyWith({
    PlanGenerationStatus? status,
    int? progress,
    int? currentStepIndex,
    String? taskId,
    String? planId,
    String? errorMessage,
    String? currentNode,
    LegacyPlanHandoff? handoff,
    DietPlanDetail? result,
    List<PlanGenerationLog>? logs,
    Map<int, WeekGenerationStatus>? weekStatuses,
    bool clearTaskId = false,
    bool clearPlanId = false,
    bool clearError = false,
    bool clearCurrentNode = false,
    bool clearResult = false,
  }) {
    return PlanGenerationState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      taskId: clearTaskId ? null : taskId ?? this.taskId,
      planId: clearPlanId ? null : planId ?? this.planId,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      currentNode: clearCurrentNode ? null : currentNode ?? this.currentNode,
      handoff: handoff ?? this.handoff,
      result: clearResult ? null : result ?? this.result,
      logs: logs ?? this.logs,
      weekStatuses: weekStatuses ?? this.weekStatuses,
    );
  }
}
