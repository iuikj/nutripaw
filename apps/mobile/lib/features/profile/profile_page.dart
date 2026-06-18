import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../../auth/auth_controller.dart';
import '../../shared/nutri_shell.dart';
import '../main_tabs/main_tab_widgets.dart';
import 'profile_state.dart';
import 'profile_view_model.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileViewModelProvider);
    return NutriScaffold(
      header: const NutriHeader(
        title: 'Profile',
        subtitle: 'Account, pets, and preferences',
      ),
      body: profile.when(
        loading: () => const PageSkeleton(),
        error: (error, _) => MainTabContent(
          child: NutriInlineAlert(
            title: 'Profile unavailable',
            message: error.toString(),
            variant: NutriBadgeVariant.destructive,
          ),
        ),
        data: (state) => _ProfileContent(state: state),
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          _UserCard(user: state.user),
          const SizedBox(height: NutriPawSpacing.lg),
          SectionHeader(
            title: 'Pets',
            subtitle: '${state.pets.length} profiles',
            trailing: NutriButton(
              size: NutriButtonSize.small,
              icon: Icons.add_rounded,
              onPressed: () => NutriToast.show(
                context,
                'Onboarding route is preserved for the secondary flow task.',
                variant: NutriToastVariant.info,
                id: 'profile-onboarding',
              ),
              child: const Text('Add'),
            ),
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          if (state.pets.isEmpty)
            EmptyStateCard(
              icon: Icons.pets_rounded,
              title: 'No pets yet',
              message: 'Add your first pet to unlock plans and reminders.',
              action: NutriButton(
                icon: Icons.add_rounded,
                onPressed: () => NutriToast.show(
                  context,
                  'Pet onboarding lands in the secondary flow parity task.',
                  variant: NutriToastVariant.info,
                  id: 'empty-pets',
                ),
                child: const Text('Add pet'),
              ),
            )
          else
            for (final pet in state.pets) ...[
              NutriPetCard(
                pet: NutriPetOption(
                  id: pet.id,
                  name: pet.name,
                  subtitle: pet.subtitle,
                  speciesIcon: pet.type == 'cat'
                      ? Icons.pets_rounded
                      : Icons.cruelty_free_rounded,
                ),
                onTap: () => NutriToast.show(
                  context,
                  'Pet edit route is tracked by secondary flow parity.',
                  variant: NutriToastVariant.info,
                  id: 'pet-edit',
                ),
                onEdit: () => NutriToast.show(
                  context,
                  'Pet edit route is tracked by secondary flow parity.',
                  variant: NutriToastVariant.info,
                  id: 'pet-edit',
                ),
                onDelete: () => _deletePet(context, ref, pet),
              ),
              const SizedBox(height: NutriPawSpacing.sm),
            ],
          const SizedBox(height: NutriPawSpacing.lg),
          _SettingsCard(state: state),
        ],
      ),
    );
  }

  Future<void> _deletePet(BuildContext context, WidgetRef ref, Pet pet) async {
    final confirmed = await showNutriConfirmDialog(
      context: context,
      title: 'Delete ${pet.name}?',
      message: 'This removes the pet profile from this device view.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    await ref.read(profileViewModelProvider.notifier).deletePet(pet.id);
    if (context.mounted) {
      NutriToast.show(
        context,
        '${pet.name} deleted.',
        variant: NutriToastVariant.success,
        id: 'delete-pet',
      );
    }
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NutriPawCard(
      child: Row(
        children: [
          NutriPetAvatar(
            name: user.displayName,
            icon: Icons.person_rounded,
            size: 60,
          ),
          const SizedBox(width: NutriPawSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  user.email,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: NutriPawColors.textMutedFor(theme.brightness),
                  ),
                ),
              ],
            ),
          ),
          NutriBadge(
            label: user.isPro ? 'Pro' : 'Free',
            variant: user.isPro
                ? NutriBadgeVariant.primary
                : NutriBadgeVariant.neutral,
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends ConsumerWidget {
  const _SettingsCard({required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NutriPawCard(
      child: Column(
        children: [
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dark mode'),
            subtitle: const Text('Preference state is preserved in Flutter.'),
            value: state.darkMode,
            onChanged: (value) {
              ref.read(profileViewModelProvider.notifier).toggleTheme(value);
              NutriToast.show(
                context,
                value ? 'Dark mode selected.' : 'Light mode selected.',
                variant: NutriToastVariant.info,
                id: 'theme-toggle',
              );
            },
          ),
          const NutriSeparator(),
          NutriListRow(
            title: 'Edit profile',
            subtitle: 'Name, phone, and avatar route is preserved.',
            leading: const Icon(Icons.edit_rounded),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => NutriToast.show(
              context,
              'Profile edit lands in the secondary flow parity task.',
              variant: NutriToastVariant.info,
              id: 'profile-edit',
            ),
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          NutriListRow(
            title: 'Delete account',
            subtitle: 'Destructive account flow remains guarded.',
            leading: const Icon(Icons.warning_rounded),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showNutriConfirmDialog(
              context: context,
              title: 'Delete account?',
              message: 'Account deletion is disabled in this native preview.',
              confirmLabel: 'Understood',
              destructive: true,
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
          NutriButton(
            fullWidth: true,
            variant: NutriButtonVariant.destructive,
            icon: Icons.logout_rounded,
            onPressed: () => _logout(context, ref),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showNutriConfirmDialog(
      context: context,
      title: 'Log out?',
      message: 'You can sign back in from any protected tab.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    await ref.read(authControllerProvider.notifier).logout();
    ref.read(planShellStatusProvider.notifier).state = PlanShellStatus.idle;
    if (context.mounted) {
      context.go('/');
      NutriToast.show(
        context,
        'Logged out.',
        variant: NutriToastVariant.success,
        id: 'logout',
      );
    }
  }
}
