import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_design_system/mobile_design_system.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../app_providers.dart';
import '../../shared/nutri_shell.dart';

class AguiWebViewPage extends ConsumerStatefulWidget {
  const AguiWebViewPage({super.key});

  @override
  ConsumerState<AguiWebViewPage> createState() => _AguiWebViewPageState();
}

class _AguiWebViewPageState extends ConsumerState<AguiWebViewPage> {
  late final WebViewController _controller;
  var _progress = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final environment = ref.read(mobileEnvironmentProvider);
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) => setState(() => _progress = progress),
          onPageStarted: (_) => setState(() => _errorMessage = null),
          onWebResourceError: (error) {
            setState(() => _errorMessage = error.description);
          },
        ),
      )
      ..loadRequest(environment.detailedPlanningUri);
  }

  @override
  Widget build(BuildContext context) {
    return NutriScaffold(
      scrollable: false,
      padding: EdgeInsets.zero,
      header: NutriHeader(
        title: 'Detailed Plan',
        subtitle: ref.watch(mobileEnvironmentProvider).detailedPlanningUri.host,
        onBack: () => context.go('/plan/create'),
        right: NutriIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Reload',
          onPressed: () => _controller.reload(),
        ),
      ),
      body: Column(
        children: [
          if (_progress < 100) LinearProgressIndicator(value: _progress / 100),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: NutriInlineAlert(
                title: 'WebView error',
                message: _errorMessage!,
                variant: NutriBadgeVariant.destructive,
              ),
            ),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}
