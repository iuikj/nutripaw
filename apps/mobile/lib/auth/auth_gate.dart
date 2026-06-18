import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../shared/nutri_shell.dart';
import 'auth_controller.dart';

class PreviewableRoute extends ConsumerWidget {
  const PreviewableRoute({
    required this.title,
    required this.contextLabel,
    required this.target,
    required this.child,
    super.key,
  });

  final String title;
  final String contextLabel;
  final String target;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (auth.isAuthenticated || target == '/') {
      return child;
    }

    return RestrictedPreview(
      title: title,
      contextLabel: contextLabel,
      target: target,
    );
  }
}

class ProtectedRoute extends ConsumerWidget {
  const ProtectedRoute({
    required this.title,
    required this.contextLabel,
    required this.target,
    required this.child,
    super.key,
  });

  final String title;
  final String contextLabel;
  final String target;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (auth.isAuthenticated) {
      return child;
    }

    return RestrictedPreview(
      title: title,
      contextLabel: contextLabel,
      target: target,
      strict: true,
    );
  }
}

class RestrictedPreview extends ConsumerWidget {
  const RestrictedPreview({
    required this.title,
    required this.contextLabel,
    required this.target,
    this.strict = false,
    super.key,
  });

  final String title;
  final String contextLabel;
  final String target;
  final bool strict;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NutriScaffold(
      scrollable: false,
      header: NutriHeader(title: title),
      body: Center(
        child: NutriPawCard(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  strict ? Icons.lock_rounded : Icons.visibility_rounded,
                  size: 52,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: NutriPawSpacing.lg),
                Text(
                  strict ? 'Sign in required' : 'Preview mode',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: NutriPawSpacing.sm),
                Text(
                  contextLabel,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: NutriPawColors.textMutedFor(
                      Theme.of(context).brightness,
                    ),
                  ),
                ),
                const SizedBox(height: NutriPawSpacing.lg),
                NutriButton(
                  fullWidth: true,
                  icon: Icons.login_rounded,
                  onPressed: () {
                    ref
                        .read(authControllerProvider.notifier)
                        .promptAuth(target: target, contextLabel: contextLabel);
                  },
                  child: const Text('Sign in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
