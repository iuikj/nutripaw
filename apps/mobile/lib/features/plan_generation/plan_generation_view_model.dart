import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_api/mobile_api.dart';

import '../../app_providers.dart';
import '../../auth/auth_controller.dart';
import '../main_tabs/main_tab_demo_data.dart';
import 'plan_generation_notifications.dart';
import 'plan_generation_state.dart';

final planGenerationViewModelProvider =
    NotifierProvider<PlanGenerationViewModel, PlanGenerationState>(
      PlanGenerationViewModel.new,
    );

class PlanGenerationViewModel extends Notifier<PlanGenerationState> {
  Timer? _pollingTimer;
  var _pollDelay = _pollBase;
  var _runToken = 0;

  static const _maxLogs = 200;
  static const _pollBase = Duration(seconds: 3);
  static const _pollMax = Duration(seconds: 12);

  static const _eventTypeToStepIndex = {
    'research_starting': 0,
    'plan_created': 0,
    'plan_updated': 0,
    'task_delegating': 0,
    'research_task_delegating': 0,
    'research_finalizing': 0,
    'dispatching': 1,
    'week_planning': 1,
    'week_searching': 1,
    'week_plan_ready': 1,
    'week_writing': 1,
    'week_completed': 1,
    'gathering': 2,
    'structuring': 2,
    'structured': 2,
    'completed': 2,
  };

  static const _weekEventMap = {
    'week_planning': WeekGenerationStatus(
      status: 'planning',
      label: 'Planning',
    ),
    'week_searching': WeekGenerationStatus(
      status: 'searching',
      label: 'Searching',
    ),
    'week_plan_ready': WeekGenerationStatus(
      status: 'writing',
      label: 'Writing',
    ),
    'week_writing': WeekGenerationStatus(status: 'writing', label: 'Writing'),
    'week_completed': WeekGenerationStatus(status: 'completed', label: 'Done'),
  };

  @override
  PlanGenerationState build() {
    ref.onDispose(() {
      _runToken++;
      _pollingTimer?.cancel();
    });
    return const PlanGenerationState();
  }

  void prepareFromPlanCreate({
    required Pet pet,
    required String specialRequirements,
  }) {
    _runToken++;
    _pollingTimer?.cancel();
    state = PlanGenerationState(
      handoff: LegacyPlanHandoff(
        pet: pet,
        specialRequirements: specialRequirements.trim(),
      ),
    );
  }

  Future<void> startIfNeeded() async {
    if (state.status == PlanGenerationStatus.generating ||
        state.status == PlanGenerationStatus.completed) {
      return;
    }
    final handoff = state.handoff;
    if (handoff == null) {
      await _failGeneration('Missing pet information for plan generation.');
      return;
    }

    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      await _runPreviewGeneration(handoff);
      return;
    }
    await _startRealGeneration(handoff);
  }

  Future<bool> resumePendingTask() async {
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      return false;
    }

    final preferences = await ref.read(appPreferencesProvider.future);
    final taskId = preferences.pendingPlanTaskId;
    if (taskId == null || taskId.isEmpty) {
      return false;
    }

    final token = ++_runToken;
    final api = ref.read(apiClientProvider);
    try {
      final task = await api.getTask(taskId);
      if (!_isCurrent(token)) {
        return true;
      }

      if (task.status == 'completed') {
        final result = await api.getTaskResult(taskId);
        await _completeGeneration(
          token,
          completedPlanId: _extractPlanId(result),
          resultPayload: result,
          logMessage: 'Recovered the completed generation task.',
        );
        return true;
      }

      if (task.status == 'failed' || task.status == 'cancelled') {
        await preferences.clearPendingPlanTask();
        return false;
      }

      state = state.copyWith(
        status: PlanGenerationStatus.generating,
        progress: task.progress,
        taskId: taskId,
        currentNode: task.currentNode,
        clearError: true,
        clearResult: true,
        weekStatuses: PlanGenerationState.initialWeekStatuses,
      );
      _addLog('Recovered an unfinished generation task.');
      await _consumeResumeStream(token, taskId);
      if (_isCurrent(token) &&
          state.status == PlanGenerationStatus.generating) {
        _addLog('Resume stream ended; polling for task status.');
        _startPolling(token);
      }
      return true;
    } catch (_) {
      await preferences.clearPendingPlanTask();
      return false;
    }
  }

  Future<void> retry() async {
    if (state.handoff == null) {
      await _failGeneration('Missing pet information for plan generation.');
      return;
    }
    await resetGeneration(keepHandoff: true);
    await startIfNeeded();
  }

  Future<void> cancelGeneration({bool cancelBackend = true}) async {
    final taskId = state.taskId;
    final api = ref.read(apiClientProvider);
    final auth = ref.read(authControllerProvider);
    _runToken++;
    _pollingTimer?.cancel();
    if (cancelBackend &&
        taskId != null &&
        auth.isAuthenticated &&
        !auth.mockMode) {
      try {
        await api.cancelTask(taskId);
      } catch (_) {
        // Leaving the page still clears the local generation state.
      }
    }
    await resetGeneration(keepHandoff: false);
  }

  Future<void> resetGeneration({bool keepHandoff = false}) async {
    _runToken++;
    _pollingTimer?.cancel();
    try {
      final preferences = await ref.read(appPreferencesProvider.future);
      await preferences.clearPendingPlanTask();
    } catch (_) {}
    await PlanGenerationNotifications.cancelCompletion();
    ref.read(planShellStatusProvider.notifier).state = PlanShellStatus.idle;
    state = PlanGenerationState(handoff: keepHandoff ? state.handoff : null);
  }

  Future<void> _startRealGeneration(LegacyPlanHandoff handoff) async {
    final token = ++_runToken;
    state = PlanGenerationState(
      status: PlanGenerationStatus.generating,
      handoff: handoff,
    );
    ref.read(planShellStatusProvider.notifier).state =
        PlanShellStatus.generating;
    await PlanGenerationNotifications.initialize();
    _addLog('Started nutrition plan generation.');

    final api = ref.read(apiClientProvider);
    try {
      await _consumeStream(token, api.createPlanStream(_requestFor(handoff)));
    } catch (error) {
      if (_isCurrent(token)) {
        _addLog('Stream connection issue: $error');
      }
    }

    if (!_isCurrent(token) || state.status != PlanGenerationStatus.generating) {
      return;
    }

    final taskId = state.taskId;
    if (taskId == null || taskId.isEmpty) {
      await _failGeneration('Connection failed before the task was created.');
      return;
    }

    _addLog('Stream ended; trying to resume the connection.');
    await _consumeResumeStream(token, taskId);
    if (_isCurrent(token) && state.status == PlanGenerationStatus.generating) {
      _addLog('Resume stream ended; polling for task status.');
      _startPolling(token);
    }
  }

  Future<void> _consumeResumeStream(int token, String taskId) async {
    try {
      await _consumeStream(
        token,
        ref.read(apiClientProvider).resumePlanStream(taskId),
      );
    } catch (error) {
      if (_isCurrent(token)) {
        _addLog('Resume connection issue: $error');
      }
    }
  }

  Future<void> _consumeStream(
    int token,
    Stream<Map<String, dynamic>> stream,
  ) async {
    await for (final event in stream) {
      if (!_isCurrent(token)) {
        return;
      }
      await _handleSseEvent(token, event);
      if (state.status != PlanGenerationStatus.generating) {
        return;
      }
    }
  }

  Future<void> _handleSseEvent(int token, Map<String, dynamic> data) async {
    final eventType = _string(data['type'] ?? data['event']) ?? 'event';

    switch (eventType) {
      case 'task_created':
        final taskId = _string(data['task_id']);
        if (taskId != null) {
          state = state.copyWith(taskId: taskId);
          final preferences = await ref.read(appPreferencesProvider.future);
          await preferences.setPendingPlanTask(
            taskId: taskId,
            startedAt: DateTime.now().millisecondsSinceEpoch,
          );
        }
        _addLog('Task created successfully.');
        return;
      case 'resumed':
        state = state.copyWith(
          progress: _int(data['progress'], fallback: state.progress),
          currentNode: _string(data['current_node'] ?? data['node']),
        );
        _addLog('Generation stream resumed.');
        return;
      case 'task_completed':
        if (_extractPlanId(data) == null &&
            (data['node'] != null || data['task_name'] != null)) {
          _addLog(
            'Subtask completed: ${_string(data['task_name'] ?? data['node'])}',
          );
          return;
        }
        await _completeGeneration(
          token,
          completedPlanId: _extractPlanId(data),
          resultPayload: data['result'],
        );
        return;
      case 'final_result':
        final result = _dietPlanFromPayload(data['data']);
        if (result != null) {
          state = state.copyWith(result: result);
        }
        _addLog('Received the final plan report.');
        return;
      case 'done':
        if (state.result != null) {
          await _completeGeneration(token, logMessage: 'Stream completed.');
        }
        return;
      case 'error':
        await _failGeneration(_string(data['error']) ?? 'Generation failed.');
        return;
      case 'node_completed':
        state = state.copyWith(
          progress: _int(data['progress'], fallback: state.progress),
        );
        return;
      default:
        break;
    }

    if (eventType == 'completed') {
      final result = _dietPlanFromPayload(data);
      if (result != null) {
        state = state.copyWith(
          result: result,
          progress: 100,
          currentStepIndex: PlanGenerationState.steps.length - 1,
        );
        _addLog('Received complete diet plan data.');
      }
    }

    final weekStatus = _weekEventMap[eventType];
    if (weekStatus != null) {
      _updateWeekStatus(_extractWeekNumber(data), weekStatus);
    }

    final stepIndex = _eventTypeToStepIndex[eventType];
    if (stepIndex != null) {
      state = state.copyWith(currentStepIndex: stepIndex);
    }

    if (data['progress'] != null) {
      state = state.copyWith(
        progress: _int(data['progress'], fallback: state.progress),
      );
    }
    final node = _string(data['node'] ?? data['current_node']);
    if (node != null) {
      state = state.copyWith(currentNode: node);
    }

    _addLog(_string(data['message'] ?? data['task_name']) ?? eventType);
  }

  Future<void> _startPolling(int token) async {
    _pollingTimer?.cancel();
    _pollDelay = _pollBase;
    await _pollOnce(token);
    if (_isCurrent(token) && state.status == PlanGenerationStatus.generating) {
      _scheduleNextPoll(token);
    }
  }

  void _scheduleNextPoll(int token) {
    _pollingTimer?.cancel();
    _pollingTimer = Timer(_pollDelay, () async {
      if (!_isCurrent(token) ||
          state.status != PlanGenerationStatus.generating) {
        return;
      }
      try {
        await _pollOnce(token);
        _pollDelay = _pollBase;
      } catch (_) {
        _pollDelay = Duration(
          milliseconds: (_pollDelay.inMilliseconds * 2).clamp(
            _pollBase.inMilliseconds,
            _pollMax.inMilliseconds,
          ),
        );
      }
      if (_isCurrent(token) &&
          state.status == PlanGenerationStatus.generating) {
        _scheduleNextPoll(token);
      }
    });
  }

  Future<void> _pollOnce(int token) async {
    final taskId = state.taskId;
    if (taskId == null || taskId.isEmpty) {
      return;
    }
    final task = await ref.read(apiClientProvider).getTask(taskId);
    if (!_isCurrent(token)) {
      return;
    }
    state = state.copyWith(
      progress: task.progress,
      currentNode: task.currentNode,
    );
    if (task.status == 'completed') {
      await _completeGeneration(token, logMessage: 'Task completed.');
      return;
    }
    if (task.status == 'failed' || task.status == 'cancelled') {
      await _failGeneration(task.errorMessage ?? 'Generation failed.');
    }
  }

  Future<void> _completeGeneration(
    int token, {
    String? completedPlanId,
    Object? resultPayload,
    String logMessage = 'Plan generation completed.',
  }) async {
    if (!_isCurrent(token)) {
      return;
    }
    _pollingTimer?.cancel();
    var result = _dietPlanFromPayload(resultPayload);
    final taskId = state.taskId;
    if (result == null && taskId != null) {
      try {
        final payload = await ref.read(apiClientProvider).getTaskResult(taskId);
        result = _dietPlanFromPayload(payload);
        completedPlanId ??= _extractPlanId(payload);
      } catch (_) {}
    }
    try {
      final preferences = await ref.read(appPreferencesProvider.future);
      await preferences.clearPendingPlanTask();
    } catch (_) {}

    state = state.copyWith(
      status: PlanGenerationStatus.completed,
      progress: 100,
      currentStepIndex: PlanGenerationState.steps.length - 1,
      planId: completedPlanId,
      result: result,
      clearError: true,
    );
    _addLog(logMessage);
    ref.read(planShellStatusProvider.notifier).state =
        PlanShellStatus.completed;
    await PlanGenerationNotifications.showCompletion(planId: completedPlanId);
  }

  Future<void> _failGeneration(String message) async {
    _pollingTimer?.cancel();
    try {
      final preferences = await ref.read(appPreferencesProvider.future);
      await preferences.clearPendingPlanTask();
    } catch (_) {}
    ref.read(planShellStatusProvider.notifier).state = PlanShellStatus.idle;
    state = state.copyWith(
      status: PlanGenerationStatus.error,
      errorMessage: message,
    );
    _addLog(message);
  }

  Future<void> _runPreviewGeneration(LegacyPlanHandoff handoff) async {
    final token = ++_runToken;
    state = PlanGenerationState(
      status: PlanGenerationStatus.generating,
      handoff: handoff,
    );
    ref.read(planShellStatusProvider.notifier).state =
        PlanShellStatus.generating;
    _addLog('Started preview generation.');
    for (var index = 0; index < PlanGenerationState.steps.length; index++) {
      if (!_isCurrent(token)) {
        return;
      }
      state = state.copyWith(
        currentStepIndex: index,
        progress: 12 + index * 28,
      );
      _addLog(PlanGenerationState.steps[index].description);
      if (index == 1) {
        for (var week = 1; week <= 4; week++) {
          _updateWeekStatus(
            week,
            const WeekGenerationStatus(status: 'completed', label: 'Done'),
          );
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 420));
    }
    await _completeGeneration(
      token,
      resultPayload: demoPlanDetail(id: 'generated-plan').rawPlanData,
      logMessage: 'Preview plan generated.',
    );
  }

  Map<String, dynamic> _requestFor(LegacyPlanHandoff handoff) {
    final pet = handoff.pet;
    return {
      if (pet.id.isNotEmpty) 'pet_id': pet.id,
      if (pet.id.isEmpty) ...{
        'pet_type': pet.type,
        if (pet.breed?.isNotEmpty == true) 'pet_breed': pet.breed,
        'pet_age': pet.age,
        'pet_weight': pet.weight,
        if (pet.healthStatus?.isNotEmpty == true)
          'health_status': pet.healthStatus,
      },
      if (handoff.specialRequirements.isNotEmpty)
        'special_requirements': handoff.specialRequirements,
    };
  }

  void _addLog(String message) {
    if (message.trim().isEmpty) {
      return;
    }
    final next = [
      ...state.logs,
      PlanGenerationLog(time: DateTime.now(), message: message),
    ];
    state = state.copyWith(
      logs: next.length > _maxLogs
          ? next.sublist(next.length - _maxLogs)
          : next,
    );
  }

  void _updateWeekStatus(int? weekNumber, WeekGenerationStatus status) {
    if (weekNumber == null || weekNumber < 1 || weekNumber > 4) {
      return;
    }
    state = state.copyWith(
      weekStatuses: {...state.weekStatuses, weekNumber: status},
    );
  }

  bool _isCurrent(int token) => token == _runToken;
}

DietPlanDetail? _dietPlanFromPayload(Object? payload) {
  final raw = _asMap(payload);
  if (raw == null || raw.isEmpty) {
    return null;
  }
  final output = _asMap(raw['output']);
  if (output != null) {
    return _dietPlanFromPayload(output['plan_data'] ?? output);
  }
  if (raw['plan_data'] != null) {
    return DietPlanDetail.fromJson(raw);
  }
  final detail = _asMap(raw['detail']);
  if (detail != null && detail['plans'] is List) {
    return _detailPlansToDietPlan(detail, _string(raw['message']));
  }
  if (raw['plans'] is List) {
    return _detailPlansToDietPlan(raw, _string(raw['ai_suggestions']));
  }
  if (raw['pet_diet_plan'] != null) {
    return _petDietPlanToDietPlan(raw);
  }
  return DietPlanDetail.fromJson(raw);
}

DietPlanDetail _detailPlansToDietPlan(
  Map<String, dynamic> detail,
  String? message,
) {
  final rawPlans = detail['plans'];
  final weeks = rawPlans is List ? rawPlans : const [];
  final days = <Map<String, dynamic>>[];
  for (final week in weeks) {
    final weekMap = _asMap(week) ?? const {};
    final weekNumber = _int(weekMap['oder'] ?? weekMap['week'], fallback: 0);
    final weeklyDietPlan = _asMap(weekMap['weekly_diet_plan']) ?? const {};
    final rawMeals = weeklyDietPlan['daily_diet_plans'];
    final meals = rawMeals is List ? rawMeals : const [];
    days.add({
      'title': weekNumber > 0 ? 'Week $weekNumber' : 'Week plan',
      'summary': _string(weekMap['diet_adjustment_principle']) ?? message,
      'meals': [
        for (var index = 0; index < meals.length; index++)
          _legacyMealToSummaryMeal(meals[index], index),
      ],
    });
  }
  return DietPlanDetail.fromJson({
    'id': _extractPlanId(detail) ?? 'generated-plan',
    'plan_data': {
      'title': 'Generated nutrition plan',
      'days': days,
      'ai_suggestions': message,
    },
  });
}

DietPlanDetail _petDietPlanToDietPlan(Map<String, dynamic> payload) {
  final monthly = _asMap(payload['pet_diet_plan']) ?? const {};
  return _detailPlansToDietPlan({
    'id': _extractPlanId(payload),
    'plans': monthly['monthly_diet_plan'] ?? const [],
    'ai_suggestions': payload['ai_suggestions'],
  }, _string(payload['ai_suggestions']));
}

Map<String, dynamic> _legacyMealToSummaryMeal(Object? meal, int index) {
  final mealMap = _asMap(meal) ?? const {};
  final foodItems = mealMap['food_items'] is List
      ? mealMap['food_items'] as List
      : const [];
  final names = [
    for (final item in foodItems)
      if (_asMap(item)?['name'] != null) _asMap(item)!['name'].toString(),
  ];
  return {
    'id': 'legacy-meal-$index',
    'title': names.isEmpty ? 'Meal ${index + 1}' : names.join(' + '),
    'type': switch (_int(mealMap['oder'], fallback: index + 1)) {
      1 => 'breakfast',
      2 => 'lunch',
      3 => 'dinner',
      _ => 'snack',
    },
    'summary': _string(mealMap['cook_method']) ?? '',
    'ingredients': names,
  };
}

String? _extractPlanId(Object? value) {
  final map = _asMap(value);
  if (map == null) {
    return null;
  }
  final detail = _asMap(map['detail']);
  final output = _asMap(map['output']);
  final taskResult = _asMap(map['task_result']);
  final candidates = [
    map['plan_id'],
    map['planId'],
    map['id'],
    taskResult?['plan_id'],
    detail?['plan_id'],
    detail?['planId'],
    detail?['id'],
    output?['plan_id'],
    output?['id'],
  ];
  for (final candidate in candidates) {
    final text = _string(candidate);
    if (text != null && text.isNotEmpty && text != 'generated-plan') {
      return text;
    }
  }
  return null;
}

int? _extractWeekNumber(Map<String, dynamic> data) {
  final node = _string(data['node']);
  if (node != null) {
    final match = RegExp(r'week_agent_(\d+)').firstMatch(node);
    if (match != null) {
      return int.tryParse(match.group(1)!);
    }
  }
  final taskName = _string(data['task_name']);
  if (taskName != null) {
    final match = RegExp(r'(\d+)').firstMatch(taskName);
    if (match != null) {
      return int.tryParse(match.group(1)!);
    }
  }
  final detail = _asMap(data['detail']);
  return _int(detail?['week']);
}

Map<String, dynamic>? _asMap(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return null;
}

String? _string(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int _int(Object? value, {int fallback = 0}) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
