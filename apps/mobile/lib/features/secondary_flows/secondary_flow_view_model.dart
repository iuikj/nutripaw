import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../../app_providers.dart';
import '../../auth/auth_controller.dart';
import '../main_tabs/main_tab_demo_data.dart';
import 'secondary_flow_state.dart';

final secondaryFlowViewModelProvider =
    NotifierProvider<SecondaryFlowViewModel, SecondaryFlowState>(
      SecondaryFlowViewModel.new,
    );

enum AvatarTarget { onboarding, profile, pet }

class SecondaryFlowViewModel extends Notifier<SecondaryFlowState> {
  @override
  SecondaryFlowState build() {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      return SecondaryFlowState.demo();
    }
    unawaited(Future<void>.microtask(_loadAuthenticated));
    return SecondaryFlowState.loading();
  }

  Future<void> _loadAuthenticated() async {
    try {
      final api = ref.read(apiClientProvider);
      final user = await api.getMe();
      final pets = await api.listPets();
      final selectedPet = pets.isEmpty ? null : pets.first;
      final today = DateTime.now();
      var records = const <WeightRecord>[];
      var meals = const <Meal>[];
      var todos = const <TodoItem>[];
      if (selectedPet != null) {
        final dateKey = formatApiDate(today);
        final results = await Future.wait<dynamic>([
          api.getWeightHistory(selectedPet.id),
          api.getMealsByDate(selectedPet.id, dateKey),
          api.getTodos(
            dateStart: dateKey,
            dateEnd: dateKey,
            petId: selectedPet.id,
          ),
        ]);
        records = results[0] as List<WeightRecord>;
        meals = (results[1] as TodayMeals).meals;
        todos = results[2] as List<TodoItem>;
      }
      state = SecondaryFlowState(
        user: user,
        pets: pets,
        profileDraft: ProfileEditDraft(
          displayName: user.displayName,
          email: user.email,
        ),
        petDrafts: {for (final pet in pets) pet.id: PetEditDraft.fromPet(pet)},
        onboardingDraft: const OnboardingDraft(),
        weightRecords: records,
        meals: meals,
        todos: todos,
        plan: demoPlanDetail(),
        selectedDate: today,
        selectedPetId: selectedPet?.id,
      );
    } catch (_) {
      state = SecondaryFlowState.loading().copyWith(
        isLoading: false,
        errorMessage: '无法加载账号资料，请稍后重试。',
      );
    }
  }

  void setOnboardingReferrer(String referrer) {
    state = state.copyWith(
      onboardingDraft: state.onboardingDraft.copyWith(referrer: referrer),
    );
  }

  void updateOnboarding(OnboardingDraft draft) {
    state = state.copyWith(onboardingDraft: draft, clearError: true);
  }

  Future<bool> completeOnboarding() async {
    final draft = state.onboardingDraft;
    if (draft.name.trim().isEmpty) {
      state = state.copyWith(errorMessage: '请输入宠物名称。');
      return false;
    }
    state = state.copyWith(isSaving: true, clearError: true);
    Pet pet;
    if (state.isPreview) {
      pet = Pet(
        id: 'pet-${DateTime.now().millisecondsSinceEpoch}',
        name: draft.name.trim(),
        type: draft.species,
        breed: draft.breed.trim().isEmpty ? null : draft.breed.trim(),
        age: draft.ageMonths,
        weight: draft.weightKg,
        gender: draft.gender,
        healthStatus: draft.healthIssues.isEmpty
            ? '新建档案'
            : draft.healthIssues.join(', '),
        specialRequirements: draft.notes.trim().isEmpty
            ? null
            : draft.notes.trim(),
        allergens: draft.allergens,
        healthIssues: draft.healthIssues,
      );
    } else {
      try {
        final api = ref.read(apiClientProvider);
        pet = await api.createPet(draft.toPetDraft());
        final avatar = draft.avatar;
        if (avatar != null) {
          final avatarUrl = await api.uploadPetAvatar(pet.id, avatar);
          pet = pet.copyWith(avatarUrl: avatarUrl);
        }
      } catch (_) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: '创建宠物或上传头像失败，请检查资料后重试。',
        );
        return false;
      }
    }
    state = state.copyWith(
      pets: [...state.pets, pet],
      petDrafts: {...state.petDrafts, pet.id: PetEditDraft.fromPet(pet)},
      onboardingDraft: const OnboardingDraft(),
      selectedPetId: pet.id,
      isSaving: false,
      avatarStatus: draft.avatar == null ? null : '宠物头像已上传。',
      clearAvatarStatus: draft.avatar == null,
      clearError: true,
    );
    return true;
  }

  void updateProfile(ProfileEditDraft draft) {
    state = state.copyWith(profileDraft: draft, clearError: true);
  }

  Future<bool> saveProfile() async {
    final draft = state.profileDraft;
    if (draft.displayName.trim().isEmpty) {
      state = state.copyWith(errorMessage: '请输入显示名称。');
      return false;
    }
    if (!draft.email.contains('@')) {
      state = state.copyWith(errorMessage: '邮箱格式看起来不正确。');
      return false;
    }
    state = state.copyWith(isSaving: true, clearError: true);
    if (!state.isPreview) {
      try {
        final api = ref.read(apiClientProvider);
        var saved = await api.updateProfile(draft.toProfileDraft());
        final avatar = draft.avatar;
        if (avatar != null) {
          final avatarUrl = await api.uploadUserAvatar(avatar);
          saved = saved.copyWith(avatarUrl: avatarUrl);
        }
        state = state.copyWith(
          user: saved,
          profileDraft: ProfileEditDraft(
            displayName: saved.displayName,
            email: saved.email,
            phone: draft.phone,
          ),
          isSaving: false,
          avatarStatus: avatar == null ? '资料已保存。' : '头像已上传。',
        );
        return true;
      } catch (_) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: '保存资料或上传头像失败，请稍后重试。',
        );
        return false;
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 120));
    state = state.copyWith(
      user: AppUser(
        id: state.user.id,
        username: state.user.username,
        email: draft.email.trim(),
        nickname: draft.displayName.trim(),
        avatarUrl: state.user.avatarUrl,
        isPro: state.user.isPro,
      ),
      isSaving: false,
      avatarStatus: draft.avatar == null ? '资料已在本地保存。' : '头像已在本地选择。',
    );
    return true;
  }

  void updatePetDraft(String petId, PetEditDraft draft) {
    state = state.copyWith(
      petDrafts: {...state.petDrafts, petId: draft},
      clearError: true,
    );
  }

  Future<bool> savePet(String petId) async {
    final draft = state.petDrafts[petId];
    if (draft == null) {
      state = state.copyWith(errorMessage: '未找到宠物档案。');
      return false;
    }
    if (draft.name.trim().isEmpty) {
      state = state.copyWith(errorMessage: '请输入宠物名称。');
      return false;
    }
    if (draft.weightKg <= 0) {
      state = state.copyWith(errorMessage: '体重必须大于 0。');
      return false;
    }
    state = state.copyWith(isSaving: true, clearError: true);
    Pet saved;
    if (state.isPreview) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final existing = state.petById(petId);
      saved = Pet(
        id: petId,
        name: draft.name.trim(),
        type: draft.species,
        breed: draft.breed.trim().isEmpty ? null : draft.breed.trim(),
        age: draft.ageMonths,
        weight: draft.weightKg,
        gender: draft.gender,
        avatarUrl: existing?.avatarUrl,
        healthStatus: existing?.healthStatus,
        specialRequirements: draft.notes.trim().isEmpty
            ? null
            : draft.notes.trim(),
        allergens: draft.allergens,
        healthIssues: draft.healthIssues,
        hasPlan: existing?.hasPlan ?? false,
        isActive: existing?.isActive ?? true,
      );
    } else {
      try {
        final api = ref.read(apiClientProvider);
        saved = await api.updatePet(petId, draft.toPetDraft());
        final avatar = draft.avatar;
        if (avatar != null) {
          final avatarUrl = await api.uploadPetAvatar(petId, avatar);
          saved = saved.copyWith(avatarUrl: avatarUrl);
        }
      } catch (_) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: '保存宠物资料或上传头像失败，请稍后重试。',
        );
        return false;
      }
    }
    state = state.copyWith(
      pets: [for (final pet in state.pets) pet.id == petId ? saved : pet],
      petDrafts: {...state.petDrafts, petId: PetEditDraft.fromPet(saved)},
      isSaving: false,
      avatarStatus: draft.avatar == null ? '宠物资料已保存。' : '宠物头像已上传。',
    );
    return true;
  }

  Future<bool> deletePet(String petId) async {
    if (!state.isPreview) {
      try {
        await ref.read(apiClientProvider).deletePet(petId);
      } catch (_) {
        state = state.copyWith(errorMessage: '删除宠物失败，请稍后重试。');
        return false;
      }
    }
    final petDrafts = {...state.petDrafts}..remove(petId);
    state = state.copyWith(
      pets: state.pets.where((pet) => pet.id != petId).toList(),
      petDrafts: petDrafts,
    );
    return true;
  }

  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void setWeightRangeDays(int days) {
    state = state.copyWith(weightRangeDays: days);
  }

  Future<void> toggleMeal(String mealId, bool completed) async {
    state = state.copyWith(
      meals: [
        for (final meal in state.meals)
          meal.id == mealId ? meal.copyWith(isCompleted: completed) : meal,
      ],
    );
    if (state.isPreview) {
      return;
    }
    try {
      final api = ref.read(apiClientProvider);
      if (completed) {
        await api.completeMeal(mealId);
      } else {
        await api.uncompleteMeal(mealId);
      }
    } catch (_) {
      state = state.copyWith(errorMessage: '更新餐食状态失败。');
    }
  }

  Future<void> addWeightRecord(String petId, NutriWeightRecordData data) async {
    WeightRecord record;
    if (state.isPreview) {
      record = WeightRecord(
        id: 'weight-${DateTime.now().millisecondsSinceEpoch}',
        petId: petId,
        weight: data.weightKg,
        recordedDate: formatApiDate(data.date),
        notes: data.note,
      );
    } else {
      try {
        record = await ref
            .read(apiClientProvider)
            .recordWeight(
              petId: petId,
              weight: data.weightKg,
              recordedDate: formatApiDate(data.date),
              notes: data.note,
            );
      } catch (_) {
        state = state.copyWith(errorMessage: '记录体重失败，请稍后重试。');
        return;
      }
    }
    state = state.copyWith(weightRecords: [record, ...state.weightRecords]);
  }

  Future<void> deleteWeightRecord(String recordId) async {
    if (!state.isPreview) {
      try {
        await ref.read(apiClientProvider).deleteWeightRecord(recordId);
      } catch (_) {
        state = state.copyWith(errorMessage: '删除体重记录失败，请稍后重试。');
        return;
      }
    }
    state = state.copyWith(
      weightRecords: state.weightRecords
          .where((record) => record.id != recordId)
          .toList(),
    );
  }

  Future<void> pickAvatar(
    ImageSource source, {
    required AvatarTarget target,
    String? petId,
  }) async {
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 82,
      );
      if (image == null) {
        state = state.copyWith(avatarStatus: '已取消选择头像。');
        return;
      }
      if (image.path.isEmpty) {
        state = state.copyWith(avatarStatus: '图片选择器未返回本地文件。');
        return;
      }
      final avatar = AvatarUploadFile(
        path: image.path,
        fileName: image.name,
        contentType: image.mimeType,
      );
      final status = state.isPreview
          ? '已选择头像：${image.name}'
          : '已选择头像：${image.name}，保存时会上传。';
      switch (target) {
        case AvatarTarget.onboarding:
          state = state.copyWith(
            onboardingDraft: state.onboardingDraft.copyWith(avatar: avatar),
            avatarStatus: status,
          );
        case AvatarTarget.profile:
          state = state.copyWith(
            profileDraft: state.profileDraft.copyWith(avatar: avatar),
            avatarStatus: status,
          );
        case AvatarTarget.pet:
          final id = petId;
          final draft = id == null ? null : state.petDrafts[id];
          if (id == null || draft == null) {
            state = state.copyWith(avatarStatus: '未找到可上传头像的宠物档案。');
            return;
          }
          state = state.copyWith(
            petDrafts: {
              ...state.petDrafts,
              id: draft.copyWith(avatar: avatar),
            },
            avatarStatus: status,
          );
      }
    } catch (_) {
      state = state.copyWith(avatarStatus: '当前环境无法使用图片选择器。');
    }
  }
}
