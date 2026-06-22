import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../shared/nutri_shell.dart';
import 'auth_controller.dart';
import 'auth_panel.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    return NutriScaffold(
      header: NutriHeader(
        title: '登录',
        onBack: () => context.canPop() ? context.pop() : context.go('/'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: NutriPawCard(
            child: AuthPanel(
              contextLabel: auth.mockMode ? 'Mock 登录模式' : '账号访问',
              showMockControls: true,
              onSuccess: (target) =>
                  context.go(target == '/login' ? '/' : target),
            ),
          ),
        ),
      ),
    );
  }
}
