import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import 'secondary_flow_state.dart';
import 'secondary_flow_view_model.dart';

class OnboardingStep1Page extends ConsumerStatefulWidget {
  const OnboardingStep1Page({this.referrer, super.key});

  final String? referrer;

  @override
  ConsumerState<OnboardingStep1Page> createState() =>
      _OnboardingStep1PageState();
}

class _OnboardingStep1PageState extends ConsumerState<OnboardingStep1Page> {
  late final TextEditingController _name = TextEditingController(
    text: ref.read(secondaryFlowViewModelProvider).onboardingDraft.name,
  );

  @override
  void initState() {
    super.initState();
    final referrer = widget.referrer;
    if (referrer != null && referrer.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(secondaryFlowViewModelProvider.notifier)
            .setOnboardingReferrer(referrer);
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(secondaryFlowViewModelProvider);
    final draft = state.onboardingDraft;
    return _SecondaryScaffold(
      title: 'Pet onboarding',
      subtitle: 'Step 1 of 3',
      backTarget: draft.referrer,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NutriStepIndicator(totalSteps: 3, currentStep: 1),
          const SizedBox(height: NutriPawSpacing.lg),
          _AvatarActionCard(
            title: 'Profile photo',
            subtitle: 'Camera and gallery entry points are native actions.',
            onPressed: () => _showAvatarActions(context),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriTextField(
            controller: _name,
            label: 'Pet name',
            hintText: 'Momo',
            required: true,
            errorText: state.errorMessage,
            onChanged: (value) => _update(draft.copyWith(name: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriSelect<String>(
            label: 'Species',
            value: draft.species,
            options: const [
              NutriSelectOption(value: 'dog', label: 'Dog'),
              NutriSelectOption(value: 'cat', label: 'Cat'),
            ],
            onChanged: (value) =>
                _update(draft.copyWith(species: value ?? draft.species)),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriButton(
            fullWidth: true,
            size: NutriButtonSize.large,
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              if (_name.text.trim().isEmpty) {
                _update(draft.copyWith(name: _name.text));
                ref
                    .read(secondaryFlowViewModelProvider.notifier)
                    .completeOnboarding();
                return;
              }
              context.go(
                '/onboarding/step2?from=${Uri.encodeComponent(draft.referrer)}',
              );
            },
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }

  void _update(OnboardingDraft draft) {
    ref.read(secondaryFlowViewModelProvider.notifier).updateOnboarding(draft);
  }

  Future<void> _showAvatarActions(BuildContext context) async {
    final source = await _pickImageSource(context);
    if (source == null) {
      return;
    }
    await ref.read(secondaryFlowViewModelProvider.notifier).pickAvatar(source);
    if (context.mounted) {
      final status = ref.read(secondaryFlowViewModelProvider).avatarStatus;
      NutriToast.show(
        context,
        status ?? 'Avatar action finished.',
        variant: NutriToastVariant.info,
        id: 'onboarding-avatar',
      );
    }
  }
}

class OnboardingStep2Page extends ConsumerWidget {
  const OnboardingStep2Page({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(secondaryFlowViewModelProvider).onboardingDraft;
    final viewModel = ref.read(secondaryFlowViewModelProvider.notifier);
    return _SecondaryScaffold(
      title: 'Pet details',
      subtitle: 'Step 2 of 3',
      backTarget:
          '/onboarding/step1?from=${Uri.encodeComponent(draft.referrer)}',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NutriStepIndicator(totalSteps: 3, currentStep: 2),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriTextField(
            label: 'Breed',
            hintText: draft.species == 'cat'
                ? 'British Shorthair'
                : 'Golden Retriever',
            controller: TextEditingController(text: draft.breed),
            onChanged: (value) =>
                viewModel.updateOnboarding(draft.copyWith(breed: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          _PickerRow(
            label: 'Age',
            value: '${draft.ageMonths} months',
            icon: Icons.cake_rounded,
            onTap: () async {
              final value = await showNutriNumberPicker(
                context: context,
                min: 1,
                max: 240,
                initialValue: draft.ageMonths,
                title: 'Choose age',
                suffix: 'm',
              );
              if (value != null) {
                viewModel.updateOnboarding(draft.copyWith(ageMonths: value));
              }
            },
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          _PickerRow(
            label: 'Weight',
            value: '${draft.weightKg.toStringAsFixed(1)} kg',
            icon: Icons.monitor_weight_rounded,
            onTap: () async {
              final value = await showNutriWeightPicker(
                context: context,
                initialValue: draft.weightKg,
              );
              if (value != null) {
                viewModel.updateOnboarding(draft.copyWith(weightKg: value));
              }
            },
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriSelect<String>(
            label: 'Gender',
            value: draft.gender,
            options: const [
              NutriSelectOption(value: 'female', label: 'Female'),
              NutriSelectOption(value: 'male', label: 'Male'),
              NutriSelectOption(value: 'unknown', label: 'Unknown'),
            ],
            onChanged: (value) =>
                viewModel.updateOnboarding(draft.copyWith(gender: value)),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriButton(
            fullWidth: true,
            size: NutriButtonSize.large,
            icon: Icons.arrow_forward_rounded,
            onPressed: () => context.go(
              '/onboarding/step3?from=${Uri.encodeComponent(draft.referrer)}',
            ),
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }
}

class OnboardingStep3Page extends ConsumerWidget {
  const OnboardingStep3Page({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(secondaryFlowViewModelProvider);
    final draft = state.onboardingDraft;
    final viewModel = ref.read(secondaryFlowViewModelProvider.notifier);
    return _SecondaryScaffold(
      title: 'Health notes',
      subtitle: 'Step 3 of 3',
      backTarget:
          '/onboarding/step2?from=${Uri.encodeComponent(draft.referrer)}',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NutriStepIndicator(totalSteps: 3, currentStep: 3),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriChipInput(
            label: 'Allergens',
            hintText: 'beef',
            values: draft.allergens,
            onChanged: (values) =>
                viewModel.updateOnboarding(draft.copyWith(allergens: values)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriChipInput(
            label: 'Health issues',
            hintText: 'joint support',
            values: draft.healthIssues,
            onChanged: (values) => viewModel.updateOnboarding(
              draft.copyWith(healthIssues: values),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriTextarea(
            label: 'Care notes',
            hintText: 'Food preferences, medication, or behavior notes',
            controller: TextEditingController(text: draft.notes),
            onChanged: (value) =>
                viewModel.updateOnboarding(draft.copyWith(notes: value)),
          ),
          if (state.errorMessage != null) ...[
            const SizedBox(height: NutriPawSpacing.md),
            NutriInlineAlert(
              message: state.errorMessage!,
              variant: NutriBadgeVariant.warning,
            ),
          ],
          const SizedBox(height: NutriPawSpacing.lg),
          NutriButton(
            fullWidth: true,
            size: NutriButtonSize.large,
            icon: Icons.check_rounded,
            onPressed: () {
              if (!viewModel.completeOnboarding()) {
                return;
              }
              NutriToast.show(
                context,
                'Pet profile created.',
                variant: NutriToastVariant.success,
                id: 'onboarding-complete',
              );
              context.go(draft.referrer);
            },
            child: const Text('Finish onboarding'),
          ),
        ],
      ),
    );
  }
}

class ProfileEditPage extends ConsumerStatefulWidget {
  const ProfileEditPage({super.key});

  @override
  ConsumerState<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends ConsumerState<ProfileEditPage> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(secondaryFlowViewModelProvider).profileDraft;
    _name = TextEditingController(text: draft.displayName);
    _email = TextEditingController(text: draft.email);
    _phone = TextEditingController(text: draft.phone);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(secondaryFlowViewModelProvider);
    final draft = state.profileDraft;
    return _SecondaryScaffold(
      title: 'Edit profile',
      subtitle: 'Avatar, name, phone, and email',
      backTarget: '/profile',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AvatarActionCard(
            title: state.user.displayName,
            subtitle: state.avatarStatus ?? 'Choose camera or gallery.',
            onPressed: () => _showAvatarActions(context),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriTextField(
            controller: _name,
            label: 'Name',
            required: true,
            errorText: state.errorMessage,
            onChanged: (value) => _update(draft.copyWith(displayName: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriTextField(
            controller: _phone,
            label: 'Phone',
            keyboardType: TextInputType.phone,
            onChanged: (value) => _update(draft.copyWith(phone: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriTextField(
            controller: _email,
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            required: true,
            onChanged: (value) => _update(draft.copyWith(email: value)),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriButton(
            fullWidth: true,
            size: NutriButtonSize.large,
            isLoading: state.isSaving,
            icon: Icons.save_rounded,
            onPressed: () async {
              final saved = await ref
                  .read(secondaryFlowViewModelProvider.notifier)
                  .saveProfile();
              if (saved && context.mounted) {
                NutriToast.show(
                  context,
                  'Profile saved.',
                  variant: NutriToastVariant.success,
                  id: 'profile-save',
                );
                context.go('/profile');
              }
            },
            child: const Text('Save profile'),
          ),
        ],
      ),
    );
  }

  void _update(ProfileEditDraft draft) {
    ref.read(secondaryFlowViewModelProvider.notifier).updateProfile(draft);
  }

  Future<void> _showAvatarActions(BuildContext context) async {
    final source = await _pickImageSource(context);
    if (source == null) {
      return;
    }
    await ref.read(secondaryFlowViewModelProvider.notifier).pickAvatar(source);
    if (context.mounted) {
      NutriToast.show(
        context,
        ref.read(secondaryFlowViewModelProvider).avatarStatus ??
            'Avatar action finished.',
        variant: NutriToastVariant.info,
        id: 'profile-avatar',
      );
    }
  }
}

class PetEditPage extends ConsumerWidget {
  const PetEditPage({required this.petId, super.key});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(secondaryFlowViewModelProvider);
    final pet = state.petById(petId);
    final draft = state.petDrafts[petId];
    if (pet == null || draft == null) {
      return _SecondaryScaffold(
        title: 'Pet edit',
        backTarget: '/profile',
        body: EmptyStateCard(
          icon: Icons.pets_rounded,
          title: 'Pet not found',
          message: 'The profile may have been deleted.',
          action: NutriButton(
            icon: Icons.arrow_back_rounded,
            onPressed: () => context.go('/profile'),
            child: const Text('Back to profile'),
          ),
        ),
      );
    }

    final viewModel = ref.read(secondaryFlowViewModelProvider.notifier);
    return _SecondaryScaffold(
      title: 'Edit ${pet.name}',
      subtitle: pet.subtitle,
      backTarget: '/profile',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AvatarActionCard(
            title: draft.name,
            subtitle:
                state.avatarStatus ?? 'Pet avatar uses native image actions.',
            icon: draft.species == 'cat'
                ? Icons.pets_rounded
                : Icons.cruelty_free_rounded,
            onPressed: () async {
              final source = await _pickImageSource(context);
              if (source != null) {
                await viewModel.pickAvatar(source);
              }
            },
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriTextField(
            label: 'Name',
            required: true,
            controller: TextEditingController(text: draft.name),
            errorText: state.errorMessage,
            onChanged: (value) =>
                viewModel.updatePetDraft(petId, draft.copyWith(name: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriSelect<String>(
            label: 'Species',
            value: draft.species,
            options: const [
              NutriSelectOption(value: 'dog', label: 'Dog'),
              NutriSelectOption(value: 'cat', label: 'Cat'),
            ],
            onChanged: (value) => viewModel.updatePetDraft(
              petId,
              draft.copyWith(species: value ?? draft.species),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriTextField(
            label: 'Breed',
            controller: TextEditingController(text: draft.breed),
            onChanged: (value) =>
                viewModel.updatePetDraft(petId, draft.copyWith(breed: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          _PickerRow(
            label: 'Age',
            value: '${draft.ageMonths} months',
            icon: Icons.cake_rounded,
            onTap: () async {
              final value = await showNutriNumberPicker(
                context: context,
                min: 1,
                max: 240,
                initialValue: draft.ageMonths,
                title: 'Choose age',
                suffix: 'm',
              );
              if (value != null) {
                viewModel.updatePetDraft(
                  petId,
                  draft.copyWith(ageMonths: value),
                );
              }
            },
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          _PickerRow(
            label: 'Weight',
            value: '${draft.weightKg.toStringAsFixed(1)} kg',
            icon: Icons.monitor_weight_rounded,
            onTap: () async {
              final value = await showNutriWeightPicker(
                context: context,
                initialValue: draft.weightKg,
              );
              if (value != null) {
                viewModel.updatePetDraft(
                  petId,
                  draft.copyWith(weightKg: value),
                );
              }
            },
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriChipInput(
            label: 'Allergens',
            values: draft.allergens,
            onChanged: (values) => viewModel.updatePetDraft(
              petId,
              draft.copyWith(allergens: values),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriChipInput(
            label: 'Health issues',
            values: draft.healthIssues,
            onChanged: (values) => viewModel.updatePetDraft(
              petId,
              draft.copyWith(healthIssues: values),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriButton(
            fullWidth: true,
            size: NutriButtonSize.large,
            isLoading: state.isSaving,
            icon: Icons.save_rounded,
            onPressed: () async {
              final saved = await viewModel.savePet(petId);
              if (saved && context.mounted) {
                NutriToast.show(
                  context,
                  'Pet profile saved.',
                  variant: NutriToastVariant.success,
                  id: 'pet-save',
                );
                context.go('/profile');
              }
            },
            child: const Text('Save pet'),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriButton(
            fullWidth: true,
            variant: NutriButtonVariant.destructive,
            icon: Icons.delete_rounded,
            onPressed: () => _confirmDelete(context, ref, pet),
            child: const Text('Delete pet'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Pet pet,
  ) async {
    final confirmed = await showNutriConfirmDialog(
      context: context,
      title: 'Delete ${pet.name}?',
      message: 'This removes the pet profile from the native app view.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    ref.read(secondaryFlowViewModelProvider.notifier).deletePet(pet.id);
    if (context.mounted) {
      NutriToast.show(
        context,
        '${pet.name} deleted.',
        variant: NutriToastVariant.success,
        id: 'pet-delete',
      );
      context.go('/profile');
    }
  }
}

class WeightTrendPage extends ConsumerWidget {
  const WeightTrendPage({required this.petId, super.key});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(secondaryFlowViewModelProvider);
    final pet = state.petById(petId) ?? state.selectedPet;
    final records = state.weightRecords
        .where((record) => record.petId == pet.id)
        .toList();
    final latest = records.isEmpty ? null : records.first;
    return _SecondaryScaffold(
      title: 'Weight trend',
      subtitle: pet.name,
      backTarget: '/profile',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NutriMetricCard(
                  label: 'Latest',
                  value: latest == null
                      ? '-- kg'
                      : '${latest.weight.toStringAsFixed(1)} kg',
                  subtitle: latest?.recordedDate,
                  icon: Icons.monitor_weight_rounded,
                ),
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              Expanded(
                child: NutriMetricCard(
                  label: 'Records',
                  value: '${records.length}',
                  subtitle: 'history entries',
                  icon: Icons.insights_rounded,
                  accentColor: NutriPawColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriPawCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                  title: 'Trend',
                  subtitle: 'Recent weight records',
                ),
                const SizedBox(height: NutriPawSpacing.md),
                for (final record in records) ...[
                  Row(
                    children: [
                      SizedBox(width: 84, child: Text(record.recordedDate)),
                      Expanded(
                        child: NutriProgressBar(
                          value: (record.weight / 40).clamp(0, 1),
                        ),
                      ),
                      const SizedBox(width: NutriPawSpacing.sm),
                      Text('${record.weight.toStringAsFixed(1)} kg'),
                    ],
                  ),
                  const SizedBox(height: NutriPawSpacing.sm),
                ],
              ],
            ),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          SectionHeader(
            title: 'History',
            trailing: NutriButton(
              size: NutriButtonSize.small,
              icon: Icons.add_rounded,
              onPressed: () => _recordWeight(context, ref, pet),
              child: const Text('Record'),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          if (records.isEmpty)
            EmptyStateCard(
              icon: Icons.monitor_weight_rounded,
              title: 'No weight records',
              message: 'Record the first weight to start the chart.',
              action: NutriButton(
                icon: Icons.add_rounded,
                onPressed: () => _recordWeight(context, ref, pet),
                child: const Text('Record weight'),
              ),
            )
          else
            for (final record in records) ...[
              NutriListRow(
                title: '${record.weight.toStringAsFixed(1)} kg',
                subtitle: record.notes ?? record.recordedDate,
                leading: const Icon(Icons.monitor_weight_rounded),
                trailing: NutriActionMenuButton(
                  title: record.recordedDate,
                  actions: [
                    NutriActionItem(
                      label: 'Delete',
                      icon: Icons.delete_rounded,
                      destructive: true,
                      onSelected: () => _deleteWeight(context, ref, record),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NutriPawSpacing.sm),
            ],
        ],
      ),
    );
  }

  Future<void> _recordWeight(
    BuildContext context,
    WidgetRef ref,
    Pet pet,
  ) async {
    final data = await showNutriWeightRecordSheet(
      context: context,
      initialValue: NutriWeightRecordData(
        weightKg: pet.weight,
        date: DateTime.now(),
      ),
      petName: pet.name,
      petSubtitle: pet.breed ?? pet.type,
    );
    if (data == null) {
      return;
    }
    ref
        .read(secondaryFlowViewModelProvider.notifier)
        .addWeightRecord(pet.id, data);
    if (context.mounted) {
      NutriToast.show(
        context,
        'Weight recorded.',
        variant: NutriToastVariant.success,
        id: 'weight-record',
      );
    }
  }

  Future<void> _deleteWeight(
    BuildContext context,
    WidgetRef ref,
    WeightRecord record,
  ) async {
    final confirmed = await showNutriConfirmDialog(
      context: context,
      title: 'Delete weight record?',
      message:
          '${record.weight.toStringAsFixed(1)} kg on ${record.recordedDate}',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    ref
        .read(secondaryFlowViewModelProvider.notifier)
        .deleteWeightRecord(record.id);
  }
}

class DailyDashboardPage extends ConsumerStatefulWidget {
  const DailyDashboardPage({this.initialDate, super.key});

  final DateTime? initialDate;

  @override
  ConsumerState<DailyDashboardPage> createState() => _DailyDashboardPageState();
}

class _DailyDashboardPageState extends ConsumerState<DailyDashboardPage> {
  var _syncedInitialDate = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncInitialDate();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(secondaryFlowViewModelProvider);
    final pet = state.selectedPet;
    final completed = state.meals.where((meal) => meal.isCompleted).length;
    return _SecondaryScaffold(
      title: 'Daily dashboard',
      subtitle: '${pet.name} · ${_formatLongDate(state.selectedDate)}',
      backTarget: '/calendar',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NutriMetricCard(
                  label: 'Meals',
                  value: '$completed/${state.meals.length}',
                  progress: state.meals.isEmpty
                      ? 0
                      : completed / state.meals.length,
                  icon: Icons.restaurant_rounded,
                ),
              ),
              const SizedBox(width: NutriPawSpacing.sm),
              Expanded(
                child: NutriMetricCard(
                  label: 'Calories',
                  value: '780',
                  subtitle: 'of 1320 kcal',
                  progress: 0.59,
                  icon: Icons.local_fire_department_rounded,
                  accentColor: NutriPawColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriButton(
            fullWidth: true,
            variant: NutriButtonVariant.outline,
            icon: Icons.calendar_today_rounded,
            onPressed: () async {
              final value = await showNutriDatePicker(
                context: context,
                initialDate: state.selectedDate,
              );
              if (value != null) {
                ref
                    .read(secondaryFlowViewModelProvider.notifier)
                    .selectDate(value);
              }
            },
            child: Text(_formatLongDate(state.selectedDate)),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          SectionHeader(
            title: 'Meals',
            trailing: NutriButton(
              size: NutriButtonSize.small,
              icon: Icons.monitor_weight_rounded,
              onPressed: () => _recordWeight(context, ref, pet),
              child: const Text('Weight'),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          for (final meal in state.meals) ...[
            NutriMealCard(
              title: meal.name,
              mealType: mealTypeLabel(meal.type),
              calories: '${meal.calories?.round() ?? 0} kcal',
              subtitle: meal.description,
              completed: meal.isCompleted,
              onToggleComplete: (value) {
                ref
                    .read(secondaryFlowViewModelProvider.notifier)
                    .toggleMeal(meal.id, value);
                NutriToast.show(
                  context,
                  value ? 'Meal completed.' : 'Meal reopened.',
                  variant: NutriToastVariant.success,
                  id: 'meal-${meal.id}',
                );
              },
              onTap: () => showNutriPlanMealDetailSheet(
                context: context,
                meal: NutriPlanMealDetail(
                  title: meal.name,
                  summary: meal.description ?? '',
                  ingredients: meal.foodItems,
                  nutrition: {
                    for (final entry in meal.nutritionData.entries)
                      if (entry.value is num)
                        entry.key: (entry.value as num).toDouble(),
                  },
                ),
              ),
            ),
            const SizedBox(height: NutriPawSpacing.sm),
          ],
          const SizedBox(height: NutriPawSpacing.lg),
          SectionHeader(title: 'Plan details', subtitle: state.plan.title),
          const SizedBox(height: NutriPawSpacing.sm),
          for (final day in state.plan.days.take(1))
            for (final meal in day.meals) ...[
              NutriListRow(
                title: meal.title,
                subtitle: meal.summary,
                leading: const NutriIngredientIcon(name: 'Meal'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showNutriPlanMealDetailSheet(
                  context: context,
                  meal: NutriPlanMealDetail(
                    title: meal.title,
                    summary: meal.summary,
                    ingredients: meal.ingredients,
                    nutrition: meal.nutrition,
                  ),
                ),
              ),
              const SizedBox(height: NutriPawSpacing.sm),
            ],
        ],
      ),
    );
  }

  Future<void> _recordWeight(
    BuildContext context,
    WidgetRef ref,
    Pet pet,
  ) async {
    final data = await showNutriWeightRecordSheet(
      context: context,
      initialValue: NutriWeightRecordData(
        weightKg: pet.weight,
        date: DateTime.now(),
      ),
      petName: pet.name,
      petSubtitle: pet.breed ?? pet.type,
    );
    if (data != null) {
      ref
          .read(secondaryFlowViewModelProvider.notifier)
          .addWeightRecord(pet.id, data);
      if (context.mounted) {
        NutriToast.show(
          context,
          'Weight recorded.',
          variant: NutriToastVariant.success,
          id: 'daily-weight',
        );
      }
    }
  }

  void _syncInitialDate() {
    final initialDate = widget.initialDate;
    if (_syncedInitialDate || initialDate == null) {
      return;
    }
    _syncedInitialDate = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(secondaryFlowViewModelProvider.notifier).selectDate(initialDate);
    });
  }
}

class _SecondaryScaffold extends StatelessWidget {
  const _SecondaryScaffold({
    required this.title,
    required this.body,
    this.subtitle,
    this.backTarget = '/profile',
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final String backTarget;

  @override
  Widget build(BuildContext context) {
    return NutriScaffold(
      header: NutriHeader(
        title: title,
        subtitle: subtitle,
        onBack: () => context.go(backTarget),
      ),
      body: MainTabContent(child: body),
    );
  }
}

class _AvatarActionCard extends StatelessWidget {
  const _AvatarActionCard({
    required this.title,
    required this.subtitle,
    required this.onPressed,
    this.icon = Icons.person_rounded,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return NutriPawCard(
      child: Row(
        children: [
          NutriPetAvatar(name: title, icon: icon, size: 64),
          const SizedBox(width: NutriPawSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: NutriPawColors.textMutedFor(
                      Theme.of(context).brightness,
                    ),
                  ),
                ),
              ],
            ),
          ),
          NutriIconButton(
            icon: Icons.add_a_photo_rounded,
            tooltip: 'Choose image',
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NutriListRow(
      title: label,
      subtitle: value,
      leading: Icon(icon),
      trailing: const Icon(Icons.keyboard_arrow_down_rounded),
      onTap: onTap,
    );
  }
}

Future<ImageSource?> _pickImageSource(BuildContext context) {
  return showNutriSheet<ImageSource>(
    context: context,
    title: 'Choose image',
    builder: (context) => Column(
      children: [
        NutriListRow(
          title: 'Camera',
          subtitle: 'Take a new photo',
          leading: const Icon(Icons.photo_camera_rounded),
          onTap: () => Navigator.of(context).pop(ImageSource.camera),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        NutriListRow(
          title: 'Gallery',
          subtitle: 'Select from device photos',
          leading: const Icon(Icons.photo_library_rounded),
          onTap: () => Navigator.of(context).pop(ImageSource.gallery),
        ),
      ],
    ),
  );
}

String _formatLongDate(DateTime value) {
  return '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
