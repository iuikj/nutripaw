import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import 'plan_generation_state.dart';
import 'plan_generation_view_model.dart';

class PlanGenerationPage extends ConsumerStatefulWidget {
  const PlanGenerationPage({super.key});

  @override
  ConsumerState<PlanGenerationPage> createState() => _PlanGenerationPageState();
}

class _PlanGenerationPageState extends ConsumerState<PlanGenerationPage> {
  var _started = false;
  var _navigatedToSummary = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startOrResume());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(planGenerationViewModelProvider, (previous, next) {
      if (_navigatedToSummary ||
          next.status != PlanGenerationStatus.completed) {
        return;
      }
      _navigatedToSummary = true;
      final planId = next.planId;
      final target = planId == null || planId.isEmpty
          ? '/plan/summary'
          : '/plan/summary?planId=${Uri.encodeComponent(planId)}';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go(target);
        }
      });
    });

    final state = ref.watch(planGenerationViewModelProvider);
    return PopScope(
      canPop: !state.isGenerating,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }
        _handleBack(state);
      },
      child: NutriScaffold(
        header: NutriHeader(
          title: 'Generating plan',
          subtitle: 'Legacy nutrition preview flow',
          onBack: () => _handleBack(state),
          right: _HeaderPulse(active: state.isGenerating),
        ),
        body: MainTabContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.errorMessage != null) ...[
                NutriInlineAlert(
                  title: 'Generation issue',
                  message: state.errorMessage!,
                  variant: NutriBadgeVariant.destructive,
                ),
                const SizedBox(height: NutriPawSpacing.md),
              ],
              _PetPlanningCard(state: state),
              const SizedBox(height: NutriPawSpacing.lg),
              if (state.status == PlanGenerationStatus.error)
                _ErrorActions(onRetry: _retry, onExit: _exitToCreate)
              else ...[
                _ProgressStageCard(state: state),
                const SizedBox(height: NutriPawSpacing.xl),
                _TaskChecklist(state: state),
                const SizedBox(height: NutriPawSpacing.lg),
                _TipCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startOrResume() async {
    if (_started || !mounted) {
      return;
    }
    _started = true;
    final viewModel = ref.read(planGenerationViewModelProvider.notifier);
    final resumed = await viewModel.resumePendingTask();
    if (!resumed && mounted) {
      await viewModel.startIfNeeded();
    }
  }

  Future<void> _retry() async {
    await ref.read(planGenerationViewModelProvider.notifier).retry();
  }

  Future<void> _handleBack(PlanGenerationState state) async {
    if (state.isGenerating) {
      final shouldLeave = await showNutriConfirmDialog(
        context: context,
        title: 'Cancel generation?',
        message:
            'The current progress will be discarded. Are you sure you want to leave?',
        confirmLabel: 'Leave',
        cancelLabel: 'Keep waiting',
        destructive: true,
        onConfirm: () async {
          await ref
              .read(planGenerationViewModelProvider.notifier)
              .cancelGeneration();
          return true;
        },
      );
      if (!mounted || !shouldLeave) {
        return;
      }
      _exitToCreate();
      return;
    }

    await ref
        .read(planGenerationViewModelProvider.notifier)
        .resetGeneration(keepHandoff: false);
    if (!mounted) {
      return;
    }
    _exitToCreate();
  }

  void _exitToCreate() {
    if (!mounted) {
      return;
    }
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/plan/create');
  }
}

class _PetPlanningCard extends StatelessWidget {
  const _PetPlanningCard({required this.state});

  final PlanGenerationState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pet = state.handoff?.pet;
    return NutriPawCard(
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.28),
                width: 2,
              ),
            ),
            child: SizedBox.square(
              dimension: 58,
              child: Center(
                child: Text(
                  pet?.name.isNotEmpty == true
                      ? pet!.name.substring(0, 1).toUpperCase()
                      : 'P',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: NutriPawSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Planning for ${pet?.name ?? 'your pet'}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'AI Agent is processing nutrition signals and constraints.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: NutriPawColors.textMutedFor(theme.brightness),
                  ),
                ),
              ],
            ),
          ),
          const NutriBadge(label: 'AI', icon: Icons.bolt_rounded),
        ],
      ),
    );
  }
}

class _ProgressStageCard extends StatelessWidget {
  const _ProgressStageCard({required this.state});

  final PlanGenerationState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final step = state.currentStep;
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _stepIcon(state.currentStepIndex),
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              Expanded(
                child: Text(
                  step.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              NutriBadge(
                label: state.status == PlanGenerationStatus.completed
                    ? 'Done'
                    : 'Running',
                variant: state.status == PlanGenerationStatus.completed
                    ? NutriBadgeVariant.success
                    : NutriBadgeVariant.warning,
              ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.md),
          _EventFeed(logs: state.logs),
          if (state.currentStepIndex == 1) ...[
            const SizedBox(height: NutriPawSpacing.md),
            _WeekStatusGrid(weekStatuses: state.weekStatuses),
          ],
          const SizedBox(height: NutriPawSpacing.md),
          NutriProgressBar(value: state.progress / 100, height: 7),
          const SizedBox(height: NutriPawSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  step.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: NutriPawColors.textMutedFor(theme.brightness),
                  ),
                ),
              ),
              Text(
                '${state.progress.clamp(0, 100)}%',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EventFeed extends StatelessWidget {
  const _EventFeed({required this.logs});

  final List<PlanGenerationLog> logs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recentLogs = logs.length <= 3 ? logs : logs.sublist(logs.length - 3);
    if (recentLogs.isEmpty) {
      return Text(
        'Waiting for the first generation event...',
        style: theme.textTheme.bodySmall?.copyWith(
          color: NutriPawColors.textMutedFor(theme.brightness),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = recentLogs.length - 1; index >= 0; index--)
          Padding(
            padding: EdgeInsets.only(
              top: index == recentLogs.length - 1 ? 0 : 8,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  index == recentLogs.length - 1
                      ? Icons.radio_button_checked_rounded
                      : Icons.circle_rounded,
                  size: index == recentLogs.length - 1 ? 16 : 9,
                  color: index == recentLogs.length - 1
                      ? theme.colorScheme.secondary
                      : NutriPawColors.textMutedFor(theme.brightness),
                ),
                const SizedBox(width: NutriPawSpacing.sm),
                Expanded(
                  child: Text(
                    recentLogs[index].message,
                    maxLines: index == recentLogs.length - 1 ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: index == recentLogs.length - 1
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: index == recentLogs.length - 1
                          ? NutriPawColors.textMainFor(theme.brightness)
                          : NutriPawColors.textMutedFor(theme.brightness),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _WeekStatusGrid extends StatelessWidget {
  const _WeekStatusGrid({required this.weekStatuses});

  final Map<int, WeekGenerationStatus> weekStatuses;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: NutriPawSpacing.sm,
      mainAxisSpacing: NutriPawSpacing.sm,
      childAspectRatio: 2.45,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var week = 1; week <= 4; week++)
          _WeekTile(
            week: week,
            label: const [
              'Adaptation',
              'Nutrition',
              'Variety',
              'Optimization',
            ][week - 1],
            status:
                weekStatuses[week] ??
                const WeekGenerationStatus(status: 'pending', label: 'Waiting'),
          ),
      ],
    );
  }
}

class _WeekTile extends StatelessWidget {
  const _WeekTile({
    required this.week,
    required this.label,
    required this.status,
  });

  final int week;
  final String label;
  final WeekGenerationStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final variant = switch (status.status) {
      'completed' => NutriBadgeVariant.success,
      'searching' => NutriBadgeVariant.info,
      'planning' || 'writing' => NutriBadgeVariant.warning,
      _ => NutriBadgeVariant.neutral,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.36,
        ),
        borderRadius: BorderRadius.circular(NutriPawRadius.lg),
        border: Border.all(color: NutriPawColors.borderFor(theme.brightness)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Icon(
              _weekIcon(status.status),
              size: 20,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: NutriPawSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Week $week',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: NutriPawColors.textMutedFor(theme.brightness),
                    ),
                  ),
                ],
              ),
            ),
            NutriBadge(label: status.label, variant: variant),
          ],
        ),
      ),
    );
  }
}

class _TaskChecklist extends StatelessWidget {
  const _TaskChecklist({required this.state});

  final PlanGenerationState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NutriPawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current task details',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          for (var index = 0; index < PlanGenerationState.steps.length; index++)
            Padding(
              padding: EdgeInsets.only(
                top: index == 0 ? 0 : NutriPawSpacing.sm,
              ),
              child: Row(
                children: [
                  Icon(
                    index < state.currentStepIndex
                        ? Icons.check_circle_rounded
                        : index == state.currentStepIndex
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: index <= state.currentStepIndex
                        ? theme.colorScheme.primary
                        : NutriPawColors.textMutedFor(theme.brightness),
                  ),
                  const SizedBox(width: NutriPawSpacing.sm),
                  Expanded(
                    child: Text(
                      PlanGenerationState.steps[index].title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: index == state.currentStepIndex
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: index == state.currentStepIndex
                            ? NutriPawColors.textMainFor(theme.brightness)
                            : NutriPawColors.textMutedFor(theme.brightness),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const NutriInlineAlert(
      title: 'Did you know?',
      message:
          'A structured nutrition plan can help keep meal changes gradual and easier to track.',
      variant: NutriBadgeVariant.primary,
      icon: Icons.tips_and_updates_rounded,
    );
  }
}

class _ErrorActions extends StatelessWidget {
  const _ErrorActions({required this.onRetry, required this.onExit});

  final VoidCallback onRetry;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NutriButton(
          fullWidth: true,
          icon: Icons.refresh_rounded,
          onPressed: onRetry,
          child: const Text('Retry generation'),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        NutriButton(
          fullWidth: true,
          variant: NutriButtonVariant.outline,
          icon: Icons.arrow_back_rounded,
          onPressed: onExit,
          child: const Text('Back to setup'),
        ),
      ],
    );
  }
}

class _HeaderPulse extends StatelessWidget {
  const _HeaderPulse({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Icon(
      active ? Icons.sync_rounded : Icons.check_circle_rounded,
      color: active
          ? Theme.of(context).colorScheme.primary
          : NutriPawColors.success,
    );
  }
}

IconData _stepIcon(int index) {
  return switch (index) {
    0 => Icons.science_rounded,
    1 => Icons.restaurant_menu_rounded,
    _ => Icons.summarize_rounded,
  };
}

IconData _weekIcon(String status) {
  return switch (status) {
    'planning' => Icons.edit_note_rounded,
    'searching' => Icons.travel_explore_rounded,
    'writing' => Icons.draw_rounded,
    'completed' => Icons.check_circle_rounded,
    _ => Icons.schedule_rounded,
  };
}
