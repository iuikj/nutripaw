import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../auth/auth_controller.dart';
import '../main_tabs/main_tab_demo_data.dart';
import '../plan_generation/plan_generation_view_model.dart';
import 'plan_summary_state.dart';

final planSummaryViewModelProvider =
    AsyncNotifierProvider.family<
      PlanSummaryViewModel,
      PlanSummaryState,
      String?
    >(PlanSummaryViewModel.new);

class PlanSummaryViewModel
    extends FamilyAsyncNotifier<PlanSummaryState, String?> {
  @override
  Future<PlanSummaryState> build(String? arg) async {
    final auth = ref.watch(authControllerProvider);
    final generatedPlan = ref.watch(planGenerationViewModelProvider).result;
    if ((arg == null || arg.isEmpty) && generatedPlan != null) {
      return PlanSummaryState(planId: null, plan: generatedPlan);
    }
    if (arg == null || arg.isEmpty) {
      return PlanSummaryState(
        planId: null,
        plan: demoEmptyPlanDetail(),
        pendingSave: false,
      );
    }
    if (!auth.isAuthenticated || auth.mockMode) {
      return PlanSummaryState(
        planId: arg,
        plan: demoPlanDetail(id: arg),
      );
    }
    try {
      final plan = await ref.read(apiClientProvider).getPlan(arg);
      return PlanSummaryState(planId: arg, plan: plan);
    } catch (_) {
      return PlanSummaryState(
        planId: arg,
        plan: demoPlanDetail(id: arg),
        errorMessage: 'Showing generated fallback while the plan route loads.',
      );
    }
  }

  void selectWeek(int index) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(current.copyWith(activeWeekIndex: index));
  }

  void togglePrinciples() {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(expandedPrinciples: !current.expandedPrinciples),
    );
  }

  void toggleSuggestions() {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(expandedSuggestions: !current.expandedSuggestions),
    );
  }

  Future<void> confirmPlan() async {
    final current = state.valueOrNull;
    final planId = current?.planId ?? current?.plan.id;
    if (current == null || planId == null || planId.isEmpty) {
      return;
    }
    state = AsyncData(current.copyWith(isConfirming: true));
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      state = AsyncData(
        current.copyWith(
          isConfirming: false,
          confirmed: true,
          pendingSave: false,
        ),
      );
      return;
    }
    try {
      await ref.read(apiClientProvider).confirmPlan(planId);
      state = AsyncData(
        current.copyWith(
          isConfirming: false,
          confirmed: true,
          pendingSave: false,
        ),
      );
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isConfirming: false,
          confirmed: true,
          locallyApplied: true,
          pendingSave: false,
          errorMessage: '计划已在本地应用，联网后可再次同步保存。',
        ),
      );
    }
  }

  Future<void> retryCreate() async {
    await ref
        .read(planGenerationViewModelProvider.notifier)
        .resetGeneration(keepHandoff: false);
  }
}
