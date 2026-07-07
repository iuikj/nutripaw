import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_core/mobile_core.dart';
import 'package:mobile_design_system/mobile_design_system.dart';
import 'package:nutripaw_mobile/auth/auth_controller.dart';
import 'package:nutripaw_mobile/features/plan_generation/plan_generation_notifications.dart';
import 'package:nutripaw_mobile/main.dart';
import 'package:nutripaw_mobile/parity/parity_fixture.dart';

const _captureKey = Key('pixel-replication-capture-root');
const _screenshotDir = '../screenshots/flutter';
const _screenSize = Size(390, 844);

final _overflowMessages = <String>[];

void main() {
  setUpAll(() async {
    PlanGenerationNotifications.debugSetEnabledForTests(false);
    _recordRenderOverflowDuringCapture();
    await _loadAuditFonts();
  });

  tearDown(() {
    if (_overflowMessages.isNotEmpty) {
      final details = _overflowMessages.join('\n\n');
      _overflowMessages.clear();
      fail('RenderFlex overflowed during screenshot capture:\n$details');
    }
  });

  testWidgets('captures fixed WebParity foundation surfaces', (tester) async {
    await _setAuditSurface(tester);
    await tester.pumpWidget(_testApp(authenticated: true));
    await tester.pumpAndSettle();

    await _capture(tester, 'home-initial');

    _goTo(tester, '/calendar');
    await tester.pumpAndSettle();
    await _capture(tester, 'calendar-initial');

    _goTo(tester, '/recipes');
    await tester.pumpAndSettle();
    await tester.tap(find.text('食材库').last);
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.widgetWithText(TextButton, '新增自定义').last);
    await _capture(tester, 'recipes-ingredient-sheet');
  });

  testWidgets('captures fixed WebParity auth drawer surface', (tester) async {
    await _setAuditSurface(tester);
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('日历').last);
    await tester.pumpAndSettle();
    await _capture(tester, 'auth-drawer');
  });
}

Future<void> _loadAuditFonts() async {
  await _loadFirstExistingFont('NutriPawCjk', const [
    r'E:\pet-food-monorepo\apps\mobile\assets\fonts\noto_sans_sc\NotoSansSC-Variable.ttf',
    r'C:\Windows\Fonts\msyh.ttc',
    r'C:\Windows\Fonts\simhei.ttf',
  ]);

  await _loadFirstExistingFont('Roboto', const [
    r'C:\Windows\Fonts\msyh.ttc',
    r'C:\Windows\Fonts\simhei.ttf',
    r'C:\Windows\Fonts\arial.ttf',
  ]);

  final flutterRoot = _flutterRootFromResolvedExecutable();
  if (flutterRoot != null) {
    await _loadFirstExistingFont('MaterialIcons', [
      '${flutterRoot.path}\\bin\\cache\\artifacts\\material_fonts\\MaterialIcons-Regular.otf',
    ]);
  }
}

Future<void> _loadFirstExistingFont(
  String family,
  List<String> candidates,
) async {
  for (final path in candidates) {
    final file = File(path);
    if (!file.existsSync()) {
      continue;
    }
    final bytes = await file.readAsBytes();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(Uint8List.fromList(bytes))));
    await loader.load();
    return;
  }
}

Directory? _flutterRootFromResolvedExecutable() {
  var dir = File(Platform.resolvedExecutable).parent;
  for (var index = 0; index < 6; index += 1) {
    if (File('${dir.path}\\bin\\flutter.bat').existsSync()) {
      return dir;
    }
    dir = dir.parent;
  }
  return null;
}

void _recordRenderOverflowDuringCapture() {
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    final message = details.exceptionAsString();
    if (message.contains('A RenderFlex overflowed')) {
      _overflowMessages.add(message);
      debugPrint('[pixel-replication] captured layout overflow: $message');
      return;
    }
    originalOnError?.call(details);
  };
}

Future<void> _setAuditSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(_screenSize);
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  try {
    await tester.scrollUntilVisible(
      finder,
      220,
      scrollable: find.byType(Scrollable).last,
    );
  } catch (_) {
    await tester.ensureVisible(finder);
  }
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _capture(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  _drainExpectedCaptureExceptions(tester);
  await expectLater(
    find.byKey(_captureKey),
    matchesGoldenFile('$_screenshotDir/$name.png'),
  );
}

void _drainExpectedCaptureExceptions(WidgetTester tester) {
  for (var index = 0; index < 20; index += 1) {
    final exception = tester.takeException();
    if (exception == null) {
      return;
    }
    final message = exception.toString();
    if (message.contains('RenderFlex overflowed') ||
        message.contains('Multiple exceptions')) {
      _overflowMessages.add(message);
      debugPrint('[pixel-replication] retained overflow evidence: $message');
      continue;
    }
    throw exception;
  }
}

void _goTo(WidgetTester tester, String path) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(NutriPawMobileApp)),
  );
  container.read(routerProvider).go(path);
}

ProviderScope _testApp({bool authenticated = false}) {
  return ProviderScope(
    overrides: [
      mobileEnvironmentProvider.overrideWithValue(
        const MobileEnvironment(
          apiBaseUrl: 'http://localhost:8000/api/v1',
          aguiBaseUrl: 'http://localhost:8000',
          aguiAgentName: 'v2agent',
          allowLocalHttp: true,
        ),
      ),
      parityFixtureProvider.overrideWithValue(ParityFixture.foundation),
      if (authenticated)
        tokenStoreProvider.overrideWithValue(
          _MemoryTokenStore(
            const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
          ),
        ),
    ],
    child: const NutriPawVisualVariantScope(
      variant: NutriPawVisualVariant.webParity,
      child: RepaintBoundary(key: _captureKey, child: NutriPawMobileApp()),
    ),
  );
}

class _MemoryTokenStore extends SecureTokenStore {
  _MemoryTokenStore([this._tokens]);

  AuthTokens? _tokens;

  @override
  Future<AuthTokens?> read() async {
    return _tokens;
  }

  @override
  Future<void> write(AuthTokens tokens) async {
    _tokens = tokens;
  }

  @override
  Future<void> clear() async {
    _tokens = null;
  }
}
