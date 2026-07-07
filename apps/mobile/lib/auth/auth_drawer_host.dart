import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import '../app_navigation.dart';
import 'auth_controller.dart';
import 'auth_panel.dart';

class AuthDrawerHost extends ConsumerStatefulWidget {
  const AuthDrawerHost({required this.child, required this.router, super.key});

  final Widget child;
  final GoRouter router;

  @override
  ConsumerState<AuthDrawerHost> createState() => _AuthDrawerHostState();
}

class _AuthDrawerHostState extends ConsumerState<AuthDrawerHost> {
  var _sheetOpen = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (previous, next) {
      if (previous?.isAuthenticated == false &&
          next.isAuthenticated &&
          next.drawerOpen) {
        widget.router.go(next.target);
        ref.read(authControllerProvider.notifier).closeAuth();
        return;
      }
      if (next.drawerOpen && !_sheetOpen) {
        _openSheet();
      }
      if (!next.drawerOpen && _sheetOpen) {
        rootNavigatorKey.currentState?.maybePop();
      }
    });

    return widget.child;
  }

  void _openSheet() {
    _sheetOpen = true;
    final navigatorContext = rootNavigatorKey.currentContext ?? context;
    showNutriSheet<void>(
      context: navigatorContext,
      maxHeightFactor: 0.96,
      initialChildSize: 0.94,
      minChildSize: 0.72,
      draggable: true,
      showCloseButton: true,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final auth = ref.watch(authControllerProvider);
            final controller = ref.read(authControllerProvider.notifier);

            return PopScope(
              canPop: !auth.submitting && auth.view == AuthView.login,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) {
                  return;
                }
                controller.handleAuthBack();
              },
              child: AuthPanel(
                contextLabel: auth.contextLabel,
                onSuccess: (target) {
                  if (target.isNotEmpty) {
                    controller.closeAuth();
                    widget.router.go(target);
                  }
                },
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      _sheetOpen = false;
      final controller = ref.read(authControllerProvider.notifier);
      if (ref.read(authControllerProvider).drawerOpen) {
        controller.closeAuth();
      }
    });
  }
}
