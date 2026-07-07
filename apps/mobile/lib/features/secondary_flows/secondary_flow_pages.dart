import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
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
      title: '创建宠物档案',
      subtitle: '第 1 步，共 3 步',
      backTarget: draft.referrer,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NutriStepIndicator(totalSteps: 3, currentStep: 1),
          const SizedBox(height: NutriPawSpacing.lg),
          _AvatarActionCard(
            title: '宠物头像',
            subtitle: '拍照或从相册选择头像。',
            onPressed: () => _showAvatarActions(context),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriTextField(
            controller: _name,
            label: '宠物名称',
            hintText: 'Momo',
            required: true,
            errorText: state.errorMessage,
            onChanged: (value) => _update(draft.copyWith(name: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriSelect<String>(
            label: '类型',
            value: draft.species,
            options: const [
              NutriSelectOption(value: 'dog', label: '狗'),
              NutriSelectOption(value: 'cat', label: '猫'),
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
            child: const Text('下一步'),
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
    await ref
        .read(secondaryFlowViewModelProvider.notifier)
        .pickAvatar(source, target: AvatarTarget.onboarding);
    if (context.mounted) {
      final status = ref.read(secondaryFlowViewModelProvider).avatarStatus;
      NutriToast.show(
        context,
        status ?? '头像操作已完成。',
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
      title: '宠物信息',
      subtitle: '第 2 步，共 3 步',
      backTarget:
          '/onboarding/step1?from=${Uri.encodeComponent(draft.referrer)}',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NutriStepIndicator(totalSteps: 3, currentStep: 2),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriTextField(
            label: '品种',
            hintText: draft.species == 'cat'
                ? 'British Shorthair'
                : 'Golden Retriever',
            controller: TextEditingController(text: draft.breed),
            onChanged: (value) =>
                viewModel.updateOnboarding(draft.copyWith(breed: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          _PickerRow(
            label: '年龄',
            value: '${draft.ageMonths} months',
            icon: Icons.cake_rounded,
            onTap: () async {
              final value = await showNutriNumberPicker(
                context: context,
                min: 1,
                max: 240,
                initialValue: draft.ageMonths,
                title: '选择年龄',
                suffix: 'm',
              );
              if (value != null) {
                viewModel.updateOnboarding(draft.copyWith(ageMonths: value));
              }
            },
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          _PickerRow(
            label: '体重',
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
            label: '性别',
            value: draft.gender,
            options: const [
              NutriSelectOption(value: 'female', label: '雌性'),
              NutriSelectOption(value: 'male', label: '雄性'),
              NutriSelectOption(value: 'unknown', label: '未知'),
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
            child: const Text('下一步'),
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
      title: '健康备注',
      subtitle: '第 3 步，共 3 步',
      backTarget:
          '/onboarding/step2?from=${Uri.encodeComponent(draft.referrer)}',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NutriStepIndicator(totalSteps: 3, currentStep: 3),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriChipInput(
            label: '过敏源',
            hintText: 'beef',
            values: draft.allergens,
            onChanged: (values) =>
                viewModel.updateOnboarding(draft.copyWith(allergens: values)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriChipInput(
            label: '健康问题',
            hintText: 'joint support',
            values: draft.healthIssues,
            onChanged: (values) => viewModel.updateOnboarding(
              draft.copyWith(healthIssues: values),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriTextarea(
            label: '护理备注',
            hintText: '饮食偏好、用药或行为备注',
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
            onPressed: () async {
              final completed = await viewModel.completeOnboarding();
              if (!completed) {
                return;
              }
              if (context.mounted) {
                NutriToast.show(
                  context,
                  '宠物档案已创建。',
                  variant: NutriToastVariant.success,
                  id: 'onboarding-complete',
                );
                context.go(draft.referrer);
              }
            },
            child: const Text('完成档案'),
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
      title: '编辑个人资料',
      backTarget: '/profile',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AvatarActionCard(
            title: draft.displayName,
            subtitle: state.avatarStatus ?? '点击更换头像',
            centered: true,
            onPressed: () => _showAvatarActions(context),
          ),
          const SizedBox(height: NutriPawSpacing.xl),
          NutriTextField(
            controller: _name,
            label: '昵称',
            prefixIcon: const Icon(Icons.person_rounded),
            required: true,
            errorText: state.errorMessage,
            onChanged: (value) => _update(draft.copyWith(displayName: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriTextField(
            controller: _email,
            label: '邮箱（不可修改）',
            prefixIcon: const Icon(Icons.email_rounded),
            enabled: false,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriTextField(
            controller: _phone,
            label: '手机号（可选）',
            prefixIcon: const Icon(Icons.phone_rounded),
            keyboardType: TextInputType.phone,
            onChanged: (value) => _update(draft.copyWith(phone: value)),
          ),
        ],
      ),
      footer: NutriButton(
        fullWidth: true,
        size: NutriButtonSize.large,
        isLoading: state.isSaving,
        icon: Icons.check_rounded,
        onPressed: () async {
          final saved = await ref
              .read(secondaryFlowViewModelProvider.notifier)
              .saveProfile();
          if (saved && context.mounted) {
            NutriToast.show(
              context,
              '资料已保存。',
              variant: NutriToastVariant.success,
              id: 'profile-save',
            );
            context.go('/profile');
          }
        },
        child: const Text('保存修改'),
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
    await ref
        .read(secondaryFlowViewModelProvider.notifier)
        .pickAvatar(source, target: AvatarTarget.profile);
    if (context.mounted) {
      NutriToast.show(
        context,
        ref.read(secondaryFlowViewModelProvider).avatarStatus ?? '头像操作已完成。',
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
        title: '编辑宠物',
        backTarget: '/profile',
        body: EmptyStateCard(
          icon: Icons.pets_rounded,
          title: '未找到宠物',
          message: '这个档案可能已被删除。',
          action: NutriButton(
            icon: Icons.arrow_back_rounded,
            onPressed: () => context.go('/profile'),
            child: const Text('返回我的'),
          ),
        ),
      );
    }

    final viewModel = ref.read(secondaryFlowViewModelProvider.notifier);
    return _SecondaryScaffold(
      title: '编辑 ${pet.name}',
      subtitle: pet.subtitle,
      backTarget: '/profile',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AvatarActionCard(
            title: draft.name,
            subtitle: state.avatarStatus ?? '宠物头像使用原生图片选择。',
            icon: draft.species == 'cat'
                ? Icons.pets_rounded
                : Icons.cruelty_free_rounded,
            onPressed: () async {
              final source = await _pickImageSource(context);
              if (source != null) {
                await viewModel.pickAvatar(
                  source,
                  target: AvatarTarget.pet,
                  petId: petId,
                );
              }
            },
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriTextField(
            label: '名称',
            required: true,
            controller: TextEditingController(text: draft.name),
            errorText: state.errorMessage,
            onChanged: (value) =>
                viewModel.updatePetDraft(petId, draft.copyWith(name: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriSelect<String>(
            label: '类型',
            value: draft.species,
            options: const [
              NutriSelectOption(value: 'dog', label: '狗'),
              NutriSelectOption(value: 'cat', label: '猫'),
            ],
            onChanged: (value) => viewModel.updatePetDraft(
              petId,
              draft.copyWith(species: value ?? draft.species),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriTextField(
            label: '品种',
            controller: TextEditingController(text: draft.breed),
            onChanged: (value) =>
                viewModel.updatePetDraft(petId, draft.copyWith(breed: value)),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          _PickerRow(
            label: '年龄',
            value: '${draft.ageMonths} months',
            icon: Icons.cake_rounded,
            onTap: () async {
              final value = await showNutriNumberPicker(
                context: context,
                min: 1,
                max: 240,
                initialValue: draft.ageMonths,
                title: '选择年龄',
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
            label: '体重',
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
            label: '过敏源',
            values: draft.allergens,
            onChanged: (values) => viewModel.updatePetDraft(
              petId,
              draft.copyWith(allergens: values),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriChipInput(
            label: '健康问题',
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
                  '宠物资料已保存。',
                  variant: NutriToastVariant.success,
                  id: 'pet-save',
                );
                context.go('/profile');
              }
            },
            child: const Text('保存宠物'),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriButton(
            fullWidth: true,
            variant: NutriButtonVariant.destructive,
            icon: Icons.delete_rounded,
            onPressed: () => _confirmDelete(context, ref, pet),
            child: const Text('删除宠物'),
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
      title: '删除 ${pet.name}？',
      message: '这会从原生应用视图中移除该宠物档案。',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    final deleted = await ref
        .read(secondaryFlowViewModelProvider.notifier)
        .deletePet(pet.id);
    if (!deleted) {
      return;
    }
    if (context.mounted) {
      NutriToast.show(
        context,
        '${pet.name} 已删除。',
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
    final displayWeight = latest?.weight ?? pet.weight;
    return _SecondaryScaffold(
      title: '体重曲线',
      backTarget: '/profile',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WeightSummaryHero(
            petName: pet.name,
            weight: displayWeight,
            hasRecords: records.isNotEmpty,
            latestDate: latest?.recordedDate,
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          _WeightRangeSelector(
            value: state.weightRangeDays,
            onChanged: ref
                .read(secondaryFlowViewModelProvider.notifier)
                .setWeightRangeDays,
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          NutriPawCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: '体重趋势',
                  trailing: Text(
                    '${records.length} 条记录',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: NutriPawColors.textMutedFor(
                        Theme.of(context).brightness,
                      ),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: NutriPawSpacing.md),
                _WeightLineChart(records: records),
              ],
            ),
          ),
          const SizedBox(height: NutriPawSpacing.lg),
          SectionHeader(title: '记录历史'),
          const SizedBox(height: NutriPawSpacing.sm),
          if (records.isEmpty)
            _WeightHistorySkeleton(
              onAdd: () => _recordWeight(context, ref, pet),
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
                      label: '删除',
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
    await ref
        .read(secondaryFlowViewModelProvider.notifier)
        .addWeightRecord(pet.id, data);
    if (context.mounted) {
      NutriToast.show(
        context,
        '体重已记录。',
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
      title: '删除体重记录？',
      message:
          '${record.recordedDate} · ${record.weight.toStringAsFixed(1)} kg',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    await ref
        .read(secondaryFlowViewModelProvider.notifier)
        .deleteWeightRecord(record.id);
  }
}

class _WeightSummaryHero extends StatelessWidget {
  const _WeightSummaryHero({
    required this.petName,
    required this.weight,
    required this.hasRecords,
    this.latestDate,
  });

  final String petName;
  final double weight;
  final bool hasRecords;
  final String? latestDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(NutriPawRadius.card),
        boxShadow: NutriPawShadows.soft(context),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hasRecords
                  ? '$petName · 最近记录 ${latestDate ?? ''}'.trim()
                  : '$petName · 当前体重\n暂无记录，点击右下角「+」开始',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: NutriPawColors.textMutedFor(theme.brightness),
                fontWeight: FontWeight.w700,
                height: 1.55,
              ),
            ),
            const SizedBox(height: NutriPawSpacing.md),
            RichText(
              text: TextSpan(
                style: theme.textTheme.displaySmall?.copyWith(
                  color: NutriPawColors.textMainFor(theme.brightness),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
                children: [
                  TextSpan(text: weight.toStringAsFixed(1)),
                  TextSpan(
                    text: ' kg',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: NutriPawColors.textMutedFor(theme.brightness),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightRangeSelector extends StatelessWidget {
  const _WeightRangeSelector({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const options = [(30, '30 天'), (90, '90 天'), (180, '半年'), (365, '1 年')];
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(NutriPawRadius.pill),
        boxShadow: NutriPawShadows.soft(context),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final option in options)
              Expanded(
                child: _WeightRangeButton(
                  label: option.$2,
                  selected: value == option.$1,
                  onTap: () => onChanged(option.$1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WeightRangeButton extends StatelessWidget {
  const _WeightRangeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NutriPawRadius.pill),
      child: AnimatedContainer(
        duration: NutriPawMotion.control,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(NutriPawRadius.pill),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            color: selected
                ? NutriPawColors.textMainLight
                : NutriPawColors.textMutedFor(theme.brightness),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _WeightHistorySkeleton extends StatelessWidget {
  const _WeightHistorySkeleton({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Column(
          children: [
            for (var index = 0; index < 3; index++) ...[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(NutriPawRadius.card),
                  boxShadow: NutriPawShadows.soft(context),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      _StaticSkeletonCircle(size: 36),
                      SizedBox(width: NutriPawSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _StaticSkeletonBar(height: 12, width: 96),
                            SizedBox(height: NutriPawSpacing.sm),
                            _StaticSkeletonBar(height: 12, width: 144),
                          ],
                        ),
                      ),
                      SizedBox(width: NutriPawSpacing.md),
                      _StaticSkeletonBar(height: 24, width: 48),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: NutriPawSpacing.md),
            ],
          ],
        ),
        Positioned(
          right: 0,
          bottom: 24,
          child: FloatingActionButton.small(
            onPressed: onAdd,
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: NutriPawColors.textMainLight,
            child: const Icon(Icons.add_rounded),
          ),
        ),
      ],
    );
  }
}

class _StaticSkeletonBar extends StatelessWidget {
  const _StaticSkeletonBar({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NutriPawColors.borderFor(
          Theme.of(context).brightness,
        ).withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(NutriPawRadius.pill),
      ),
      child: SizedBox(width: width, height: height),
    );
  }
}

class _StaticSkeletonCircle extends StatelessWidget {
  const _StaticSkeletonCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NutriPawColors.borderFor(
          Theme.of(context).brightness,
        ).withValues(alpha: 0.65),
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(dimension: size),
    );
  }
}

class _WeightLineChart extends StatelessWidget {
  const _WeightLineChart({required this.records});

  final List<WeightRecord> records;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: NutriPawColors.borderFor(
            Theme.of(context).brightness,
          ).withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(NutriPawRadius.lg),
        ),
        child: const SizedBox(height: 192),
      );
    }

    final ordered = records.reversed.toList();
    final weights = ordered.map((record) => record.weight).toList();
    final minWeight = weights.reduce((a, b) => a < b ? a : b);
    final maxWeight = weights.reduce((a, b) => a > b ? a : b);
    final minY = (minWeight - 1).clamp(0, double.infinity).toDouble();
    final maxY = maxWeight + 1;
    final spots = [
      for (var index = 0; index < ordered.length; index++)
        FlSpot(index.toDouble(), ordered[index].weight),
    ];

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          gridData: const FlGridData(show: true),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= ordered.length) {
                    return const SizedBox.shrink();
                  }
                  final date = ordered[index].recordedDate;
                  return Text(
                    date.length >= 10 ? date.substring(5) : date,
                    style: Theme.of(context).textTheme.labelSmall,
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                getTitlesWidget: (value, meta) => Text(
                  value.toStringAsFixed(0),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              barWidth: 3,
              color: NutriPawColors.primary,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: NutriPawColors.primary.withValues(alpha: 0.12),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (spots) {
                return [
                  for (final spot in spots)
                    LineTooltipItem(
                      '${spot.y.toStringAsFixed(1)} kg',
                      Theme.of(context).textTheme.labelMedium ??
                          const TextStyle(),
                    ),
                ];
              },
            ),
          ),
        ),
      ),
    );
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
      title: '每日看板',
      subtitle: '${pet.name} · ${_formatLongDate(state.selectedDate)}',
      backTarget: '/calendar',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NutriMetricCard(
                  label: '餐食',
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
                  label: '热量',
                  value: '780',
                  subtitle: '共 1320 kcal',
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
            title: '餐食',
            trailing: NutriButton(
              size: NutriButtonSize.small,
              icon: Icons.monitor_weight_rounded,
              onPressed: () => _recordWeight(context, ref, pet),
              child: const Text('体重'),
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
                  value ? '餐食已完成。' : '餐食已重新打开。',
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
          SectionHeader(title: '计划详情', subtitle: state.plan.title),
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
      await ref
          .read(secondaryFlowViewModelProvider.notifier)
          .addWeightRecord(pet.id, data);
      if (context.mounted) {
        NutriToast.show(
          context,
          '体重已记录。',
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
    this.footer,
    this.backTarget = '/profile',
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final Widget? footer;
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
      footer: footer == null
          ? null
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: MainTabContent(child: footer!),
            ),
    );
  }
}

class _AvatarActionCard extends StatelessWidget {
  const _AvatarActionCard({
    required this.title,
    required this.subtitle,
    required this.onPressed,
    this.icon = Icons.person_rounded,
    this.centered = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onPressed;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    if (centered) {
      final theme = Theme.of(context);
      return Center(
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(NutriPawRadius.pill),
          child: Column(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.surfaceContainerHighest,
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 3,
                  ),
                  boxShadow: NutriPawShadows.glow(theme.colorScheme.primary),
                ),
                child: SizedBox.square(
                  dimension: 108,
                  child: Icon(
                    icon,
                    size: 34,
                    color: NutriPawColors.textMutedFor(theme.brightness),
                  ),
                ),
              ),
              const SizedBox(height: NutriPawSpacing.md),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: NutriPawColors.textMutedFor(theme.brightness),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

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
            tooltip: '选择图片',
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
    title: '选择图片',
    builder: (context) => Column(
      children: [
        NutriListRow(
          title: '拍照',
          subtitle: '拍摄一张新照片',
          leading: const Icon(Icons.photo_camera_rounded),
          onTap: () => Navigator.of(context).pop(ImageSource.camera),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        NutriListRow(
          title: '相册',
          subtitle: '从设备照片中选择',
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
