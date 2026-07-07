import 'package:mobile_api/mobile_api.dart';

class PlanSummaryState {
  const PlanSummaryState({
    required this.plan,
    this.planId,
    this.errorMessage,
    this.activeWeekIndex = 0,
    this.expandedPrinciples = true,
    this.expandedSuggestions = false,
    this.pendingSave = true,
    this.isConfirming = false,
    this.confirmed = false,
    this.locallyApplied = false,
  });

  final String? planId;
  final DietPlanDetail plan;
  final String? errorMessage;
  final int activeWeekIndex;
  final bool expandedPrinciples;
  final bool expandedSuggestions;
  final bool pendingSave;
  final bool isConfirming;
  final bool confirmed;
  final bool locallyApplied;

  bool get hasResult => plan.days.isNotEmpty;

  String get petSubtitle {
    if (plan.petId?.isNotEmpty == true) {
      return '为 ${plan.petId} 定制';
    }
    return '为宠物定制';
  }

  DietPlanDay? get activeDay {
    if (plan.days.isEmpty) {
      return null;
    }
    final index = activeWeekIndex.clamp(0, plan.days.length - 1);
    return plan.days[index];
  }

  List<String> get principles {
    return _stringListFromRaw(
      const ['principles', 'dietary_principles', 'nutrition_principles'],
      fallback: const ['循序渐进调整食材比例，优先保证消化稳定。', '按每日完成情况观察体重、便便和精神状态。'],
    );
  }

  List<String> get suggestions {
    return _stringListFromRaw(
      const ['suggestions', 'feeding_suggestions', 'notes'],
      fallback: const ['若出现软便、呕吐或明显食欲变化，请暂停新食材并咨询兽医。', '每周复盘体重趋势，再决定是否调整热量目标。'],
    );
  }

  Map<String, double> get activeNutrition {
    final meals = activeDay?.meals ?? const <DietPlanMeal>[];
    final totals = <String, double>{};
    for (final meal in meals) {
      for (final entry in meal.nutrition.entries) {
        totals.update(
          entry.key,
          (value) => value + entry.value,
          ifAbsent: () => entry.value,
        );
      }
    }
    if (meals.isEmpty) {
      return const {};
    }
    return totals.map((key, value) => MapEntry(key, value / meals.length));
  }

  PlanSummaryState copyWith({
    String? planId,
    DietPlanDetail? plan,
    String? errorMessage,
    int? activeWeekIndex,
    bool? expandedPrinciples,
    bool? expandedSuggestions,
    bool? pendingSave,
    bool? isConfirming,
    bool? confirmed,
    bool? locallyApplied,
  }) {
    return PlanSummaryState(
      planId: planId ?? this.planId,
      plan: plan ?? this.plan,
      errorMessage: errorMessage,
      activeWeekIndex: activeWeekIndex ?? this.activeWeekIndex,
      expandedPrinciples: expandedPrinciples ?? this.expandedPrinciples,
      expandedSuggestions: expandedSuggestions ?? this.expandedSuggestions,
      pendingSave: pendingSave ?? this.pendingSave,
      isConfirming: isConfirming ?? this.isConfirming,
      confirmed: confirmed ?? this.confirmed,
      locallyApplied: locallyApplied ?? this.locallyApplied,
    );
  }

  List<String> _stringListFromRaw(
    List<String> keys, {
    required List<String> fallback,
  }) {
    for (final key in keys) {
      final value = plan.rawPlanData[key];
      if (value is List) {
        final result = value
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList();
        if (result.isNotEmpty) {
          return result;
        }
      }
      if (value is String && value.trim().isNotEmpty) {
        return [value.trim()];
      }
    }
    return fallback;
  }
}
