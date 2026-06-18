import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_core/mobile_core.dart';
import 'package:mobile_design_system/mobile_design_system.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../app_providers.dart';
import '../../auth/auth_controller.dart';
import '../../shared/nutri_shell.dart';
import '../plan_summary/plan_summary_view_model.dart';
import 'agui_webview_bridge_state.dart';

class AguiWebViewPage extends ConsumerStatefulWidget {
  const AguiWebViewPage({super.key});

  @override
  ConsumerState<AguiWebViewPage> createState() => _AguiWebViewPageState();
}

class _AguiWebViewPageState extends ConsumerState<AguiWebViewPage> {
  late final WebViewController _controller;
  late final Uri _trustedOrigin;
  var _progress = 0;
  var _isPreparingBridge = true;
  var _isConfirmingBackend = false;
  String? _errorMessage;
  String? _confirmedPlanId;
  Future<String?>? _backendConfirmation;

  @override
  void initState() {
    super.initState();
    final environment = ref.read(mobileEnvironmentProvider);
    _trustedOrigin = _originOf(environment.detailedPlanningUri);
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        aguiBridgeJavaScriptChannel,
        onMessageReceived: _handleBridgeMessage,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) {
              setState(() => _progress = progress);
            }
          },
          onPageStarted: (_) {
            if (mounted) {
              setState(() => _errorMessage = null);
            }
          },
          onNavigationRequest: _handleNavigationRequest,
          onWebResourceError: (error) {
            if (mounted) {
              setState(() => _errorMessage = error.description);
            }
          },
        ),
      );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBridge();
    });
  }

  @override
  Widget build(BuildContext context) {
    final environment = ref.watch(mobileEnvironmentProvider);
    final isBusy = _isPreparingBridge || _isConfirmingBackend;
    return NutriScaffold(
      scrollable: false,
      padding: EdgeInsets.zero,
      header: NutriHeader(
        title: 'Detailed Plan',
        subtitle: environment.detailedPlanningUri.host,
        onBack: _cancelBridge,
        right: NutriIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Reload',
          onPressed: isBusy ? null : _loadBridge,
        ),
      ),
      body: Column(
        children: [
          if (isBusy || _progress < 100)
            LinearProgressIndicator(
              value: _progress > 0 && _progress < 100 ? _progress / 100 : null,
            ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: NutriInlineAlert(
                title: 'WebView bridge issue',
                message: _errorMessage!,
                variant: NutriBadgeVariant.destructive,
              ),
            ),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }

  Future<void> _loadBridge() async {
    if (!mounted) {
      return;
    }
    setState(() {
      _isPreparingBridge = true;
      _progress = 0;
      _errorMessage = null;
    });

    final bridgeState = ref.read(aguiWebViewBridgeProvider);
    final handoff = bridgeState.pendingHandoff;
    if (handoff == null) {
      _setBridgeError('No pending AG-UI handoff payload was prepared.');
      return;
    }

    AuthTokens? tokens;
    try {
      tokens = await ref.read(tokenStoreProvider).read();
    } catch (_) {
      tokens = null;
    }

    if (!mounted) {
      return;
    }
    if (tokens == null) {
      _setBridgeError('Sign in again before opening detailed generation.');
      return;
    }

    final targetUri = ref.read(mobileEnvironmentProvider).detailedPlanningUri;
    final bootstrapHtml = _buildBootstrapHtml(
      targetUri: targetUri,
      tokens: tokens,
      handoff: handoff,
    );

    try {
      await _controller.loadHtmlString(
        bootstrapHtml,
        baseUrl: _originOf(targetUri).toString(),
      );
    } catch (error) {
      _setBridgeError('Could not open detailed generation: $error');
      return;
    }

    if (mounted) {
      setState(() => _isPreparingBridge = false);
    }
  }

  NavigationDecision _handleNavigationRequest(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);
    if (uri == null) {
      _setBridgeError('Blocked malformed WebView navigation.');
      return NavigationDecision.prevent;
    }
    if (_isTrustedNavigation(uri)) {
      return NavigationDecision.navigate;
    }

    final label = uri.host.isNotEmpty ? uri.host : uri.scheme;
    _setBridgeError('Blocked untrusted WebView navigation to $label.');
    return NavigationDecision.prevent;
  }

  bool _isTrustedNavigation(Uri uri) {
    if (uri.scheme == 'about') {
      return true;
    }
    return uri.scheme == _trustedOrigin.scheme &&
        uri.host == _trustedOrigin.host &&
        uri.port == _trustedOrigin.port;
  }

  void _handleBridgeMessage(JavaScriptMessage message) {
    _processBridgeMessage(message.message);
  }

  Future<void> _processBridgeMessage(String rawMessage) async {
    final decoded = _decodeBridgeMessage(rawMessage);
    if (decoded == null) {
      _setBridgeError('Received an invalid WebView bridge message.');
      return;
    }

    final type = _stringValue(decoded['type'] ?? decoded['event']);
    final payload = _asMap(decoded['payload']) ?? decoded;
    switch (type) {
      case 'completed':
        await _handleCompletion(payload, navigateToSummary: false);
        break;
      case 'navigate_summary':
      case 'navigate-to-plan-summary':
      case 'navigate_to_plan_summary':
        await _handleCompletion(payload, navigateToSummary: true);
        break;
      case 'failed':
      case 'error':
        _handleFailure(
          _stringValue(payload['message'] ?? payload['error']) ??
              'Detailed generation failed.',
        );
        break;
      case 'cancelled':
      case 'canceled':
      case 'back':
        _cancelBridge();
        break;
      case 'started':
        break;
      default:
        break;
    }
  }

  Future<void> _handleCompletion(
    Map<String, dynamic> payload, {
    required bool navigateToSummary,
  }) async {
    try {
      final planId = await _ensureBackendConfirmed(payload);
      if (!mounted || planId == null) {
        return;
      }
      if (navigateToSummary) {
        context.go('/plan/summary?planId=${Uri.encodeComponent(planId)}');
      }
    } catch (_) {
      // _confirmBackendState owns the displayable error.
    }
  }

  Future<String?> _ensureBackendConfirmed(Map<String, dynamic> payload) {
    if (_confirmedPlanId != null) {
      return Future.value(_confirmedPlanId);
    }
    return _backendConfirmation ??= _confirmBackendState(
      payload,
    ).whenComplete(() => _backendConfirmation = null);
  }

  Future<String?> _confirmBackendState(Map<String, dynamic> payload) async {
    final planId = _extractPlanId(payload);
    if (planId == null) {
      _setBridgeError('WebView completed without a backend plan id.');
      return null;
    }

    if (mounted) {
      setState(() {
        _isConfirmingBackend = true;
        _errorMessage = null;
      });
    }

    try {
      await ref.read(apiClientProvider).getPlan(planId);
      ref.read(planShellStatusProvider.notifier).state =
          PlanShellStatus.completed;
      ref.invalidate(planSummaryViewModelProvider(planId));
      ref.read(aguiWebViewBridgeProvider.notifier).markCompleted(planId);
      if (mounted) {
        setState(() => _confirmedPlanId = planId);
      }
      return planId;
    } catch (_) {
      const message =
          'Generation completed, but backend plan state could not be refreshed.';
      ref.read(aguiWebViewBridgeProvider.notifier).markFailed(message);
      _setBridgeError(message);
      return null;
    } finally {
      if (mounted) {
        setState(() => _isConfirmingBackend = false);
      }
    }
  }

  void _handleFailure(String message) {
    ref.read(aguiWebViewBridgeProvider.notifier).markFailed(message);
    if (mounted) {
      setState(() => _errorMessage = message);
    }
  }

  void _cancelBridge() {
    ref.read(aguiWebViewBridgeProvider.notifier).clear();
    ref.read(planShellStatusProvider.notifier).state = PlanShellStatus.idle;
    if (mounted) {
      context.go('/plan/create');
    }
  }

  void _setBridgeError(String message) {
    if (mounted) {
      setState(() {
        _errorMessage = message;
        _isPreparingBridge = false;
      });
    }
  }
}

Map<String, dynamic>? _decodeBridgeMessage(String rawMessage) {
  try {
    final decoded = jsonDecode(rawMessage);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return decoded.map((key, value) => MapEntry(key.toString(), value));
    }
  } catch (_) {
    return null;
  }
  return null;
}

Map<String, dynamic>? _asMap(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return null;
}

String? _extractPlanId(Map<String, dynamic> payload) {
  final detail = _asMap(payload['detail']);
  final candidates = [
    payload['plan_id'],
    payload['planId'],
    payload['id'],
    detail?['plan_id'],
    detail?['planId'],
    detail?['id'],
  ];
  for (final candidate in candidates) {
    final value = _stringValue(candidate);
    if (value != null && value.isNotEmpty) {
      return value;
    }
  }
  return null;
}

String? _stringValue(Object? value) {
  if (value == null) {
    return null;
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String _buildBootstrapHtml({
  required Uri targetUri,
  required AuthTokens tokens,
  required AguiWebViewHandoff handoff,
}) {
  final script =
      '''
(() => {
  localStorage.setItem('access_token', ${jsonEncode(tokens.accessToken)});
  localStorage.setItem('refresh_token', ${jsonEncode(tokens.refreshToken)});
  sessionStorage.setItem(
    ${jsonEncode(aguiPendingPayloadStorageKey)},
    ${jsonEncode(handoff.toSessionStorageValue())}
  );
  window.location.replace(${jsonEncode(targetUri.toString())});
})();
''';

  return '''
<!doctype html>
<html>
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>NutriPaw AG-UI Bridge</title>
  </head>
  <body>
    <script>${_escapeInlineScript(script)}</script>
  </body>
</html>
''';
}

String _escapeInlineScript(String script) {
  return script.replaceAll(
    RegExp('</script', caseSensitive: false),
    '<\\/script',
  );
}

Uri _originOf(Uri uri) {
  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    path: '/',
  );
}
