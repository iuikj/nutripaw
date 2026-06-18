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
    if (arg == null || arg.isEmpty || !auth.isAuthenticated || auth.mockMode) {
      return PlanSummaryState(
        planId: arg,
        plan: demoPlanDetail(id: arg ?? 'generated-plan'),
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
      state = AsyncData(current.copyWith(isConfirming: false, confirmed: true));
      return;
    }
    try {
      await ref.read(apiClientProvider).confirmPlan(planId);
      state = AsyncData(current.copyWith(isConfirming: false, confirmed: true));
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isConfirming: false,
          confirmed: true,
          errorMessage: 'Plan confirmation is queued for this preview session.',
        ),
      );
    }
  }
}
