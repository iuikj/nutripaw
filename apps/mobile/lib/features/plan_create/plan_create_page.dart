import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../../auth/auth_controller.dart';
import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import '../plan_generation/plan_generation_view_model.dart';
import 'plan_create_state.dart';
import 'plan_create_view_model.dart';

class CreatePlanPage extends ConsumerWidget {
  const CreatePlanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(createPlanViewModelProvider);
    return NutriScaffold(
      header: const NutriHeader(
        title: 'Create Plan',
        subtitle: 'Prepare a pet-aware nutrition handoff',
      ),
      body: plan.when(
        loading: () => const PageSkeleton(),
        error: (error, _) => MainTabContent(
          child: NutriInlineAlert(
            title: 'Plan setup unavailable',
            message: error.toString(),
            variant: NutriBadgeVariant.destructive,
          ),
        ),
        data: (state) => _CreatePlanContent(state: state),
      ),
    );
  }
}

class _CreatePlanContent extends ConsumerStatefulWidget {
  const _CreatePlanContent({required this.state});

  final CreatePlanState state;

  @override
  ConsumerState<_CreatePlanContent> createState() => _CreatePlanContentState();
}

class _CreatePlanContentState extends ConsumerState<_CreatePlanContent> {
  late final TextEditingController _requirements = TextEditingController(
    text: widget.state.specialRequirements,
  );

  @override
  void didUpdateWidget(covariant _CreatePlanContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.specialRequirements !=
            widget.state.specialRequirements &&
        _requirements.text != widget.state.specialRequirements) {
      _requirements.text = widget.state.specialRequirements;
    }
  }

  @override
  void dispose() {
    _requirements.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final pet = state.selectedPet;
    final auth = ref.watch(authControllerProvider);
    return MainTabContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.errorMessage != null) ...[
            NutriInlineAlert(
              message: state.errorMessage!,
              variant: NutriBadgeVariant.warning,
            ),
            const SizedBox(height: NutriPawSpacing.md),
          ],
          if (!auth.isAuthenticated)
            NutriInlineAlert(
              title: 'Preview mode',
              message: 'Sign in to run the detailed AG-UI generation handoff.',
              variant: NutriBadgeVariant.info,
            ),
          if (!auth.isAuthenticated) const SizedBox(height: NutriPawSpacing.md),
          if (state.pets.isEmpty)
            EmptyStateCard(
              icon: Icons.pets_rounded,
              title: 'Add a pet first',
              message:
                  'A plan needs pet age, weight, type, and health context.',
              action: NutriButton(
                icon: Icons.person_rounded,
                onPressed: () => context.go('/profile'),
                child: const Text('Open profile'),
              ),
            )
          else ...[
            const SectionHeader(
              title: 'Choose pet',
              subtitle: 'Plan payload uses the selected pet profile.',
            ),
            const SizedBox(height: NutriPawSpacing.sm),
            for (final option in state.pets) ...[
              NutriPetCard(
                pet: NutriPetOption(
                  id: option.id,
                  name: option.name,
                  subtitle: option.subtitle,
                  speciesIcon: option.type == 'cat'
                      ? Icons.pets_rounded
                      : Icons.cruelty_free_rounded,
                ),
                isSelected: option.id == state.selectedPetId,
                onTap: () => ref
                    .read(createPlanViewModelProvider.notifier)
                    .selectPet(option.id),
              ),
              const SizedBox(height: NutriPawSpacing.sm),
            ],
            const SizedBox(height: NutriPawSpacing.md),
            NutriTextarea(
              controller: _requirements,
              label: 'Special requirements',
              hintText: 'Allergies, budget, texture, medical notes...',
              helperText:
                  'These requirements are included in the AG-UI payload.',
              onChanged: ref
                  .read(createPlanViewModelProvider.notifier)
                  .updateRequirements,
            ),
            const SizedBox(height: NutriPawSpacing.lg),
            if (pet != null)
              NutriPawCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Handoff payload',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: NutriPawSpacing.sm),
                    Wrap(
                      spacing: NutriPawSpacing.sm,
                      runSpacing: NutriPawSpacing.sm,
                      children: [
                        NutriBadge(label: pet.typeLabel),
                        NutriBadge(
                          label: '${pet.weight.toStringAsFixed(1)} kg',
                        ),
                        if (pet.healthStatus?.isNotEmpty == true)
                          NutriBadge(label: pet.healthStatus!),
                        if (pet.allergens.isNotEmpty)
                          NutriBadge(
                            label: 'Avoid ${pet.allergens.join(', ')}',
                            variant: NutriBadgeVariant.warning,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: NutriPawSpacing.lg),
            NutriButton(
              fullWidth: true,
              size: NutriButtonSize.large,
              icon: Icons.auto_awesome_rounded,
              isLoading: state.isPreparing,
              onPressed: pet == null ? null : () => _startDetailed(context),
              child: const Text('Start detailed generation'),
            ),
            const SizedBox(height: NutriPawSpacing.sm),
            NutriButton(
              fullWidth: true,
              variant: NutriButtonVariant.outline,
              icon: Icons.hourglass_top_rounded,
              onPressed: pet == null
                  ? null
                  : () {
                      ref
                          .read(planGenerationViewModelProvider.notifier)
                          .prepareFromPlanCreate(
                            pet: pet,
                            specialRequirements: state.specialRequirements,
                          );
                      ref.read(planShellStatusProvider.notifier).state =
                          PlanShellStatus.generating;
                      context.go('/planning');
                    },
              child: const Text('Use legacy preview flow'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _startDetailed(BuildContext context) async {
    final ok = await ref
        .read(createPlanViewModelProvider.notifier)
        .prepareDetailedHandoff();
    if (!context.mounted || !ok) {
      return;
    }
    ref.read(planShellStatusProvider.notifier).state =
        PlanShellStatus.generating;
    NutriToast.show(
      context,
      'Opening AG-UI WebView handoff.',
      variant: NutriToastVariant.info,
      id: 'agui-handoff',
    );
    context.go('/planning/detailed');
  }
}
