import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_core/mobile_core.dart';
import 'package:nutripaw_mobile/auth/auth_controller.dart';
import 'package:nutripaw_mobile/features/plan_generation/plan_generation_notifications.dart';
import 'package:nutripaw_mobile/main.dart';

const _captureKey = Key('visual-audit-capture-root');
const _screenshotDir = '../screenshots/flutter';
const _screenSize = Size(390, 844);

void main() {
  setUpAll(() {
    PlanGenerationNotifications.debugSetEnabledForTests(false);
    _ignoreRenderOverflowDuringCapture();
    return _loadAuditFonts();
  });

  testWidgets('captures home surfaces', (tester) async {
    await _setAuditSurface(tester);
    await tester.pumpWidget(_testApp(authenticated: true));
    await tester.pumpAndSettle();
    await _capture(tester, 'home-initial');

    await tester.tap(find.byTooltip('展开月历'));
    await tester.pumpAndSettle();
    await _capture(tester, 'home-expanded-calendar');

    await _tapVisible(tester, find.text('Chicken pumpkin breakfast').first);
    await _capture(tester, 'home-meal-detail');
  });

  testWidgets('captures home weight sheet', (tester) async {
    await _setAuditSurface(tester);
    await tester.pumpWidget(_testApp(authenticated: true));
    await tester.pumpAndSettle();

    final recordWeight = find.widgetWithText(TextButton, '记录体重').last;
    await _tapVisible(tester, recordWeight);
    await _capture(tester, 'home-weight-record-sheet');
  });

  testWidgets('captures calendar surfaces', (tester) async {
    await _setAuditSurface(tester);
    await tester.pumpWidget(_testApp(authenticated: true));
    await tester.pumpAndSettle();

    _goTo(tester, '/calendar');
    await tester.pumpAndSettle();
    await _capture(tester, 'calendar-initial');

    await tester.tap(find.widgetWithText(TextButton, '新增').last);
    await tester.pumpAndSettle();
    await _capture(tester, 'calendar-todo-sheet');
  });

  testWidgets('captures recipes surfaces', (tester) async {
    await _setAuditSurface(tester);
    await tester.pumpWidget(_testApp(authenticated: true));
    await tester.pumpAndSettle();

    _goTo(tester, '/recipes');
    await tester.pumpAndSettle();
    await _capture(tester, 'recipes-plans');

    await tester.tap(find.text('食材库'));
    await tester.pumpAndSettle();
    await _capture(tester, 'recipes-ingredients');

    await tester.tap(find.widgetWithText(TextButton, '新增自定义').last);
    await tester.pumpAndSettle();
    await _capture(tester, 'recipes-ingredient-sheet');
  });

  testWidgets('captures plan surfaces', (tester) async {
    await _setAuditSurface(tester);
    await tester.pumpWidget(_testApp(authenticated: true));
    await tester.pumpAndSettle();

    _goTo(tester, '/plan/create');
    await tester.pumpAndSettle();
    await _capture(tester, 'plan-create');

    _goTo(tester, '/plan/summary?planId=plan-momo-active');
    await tester.pumpAndSettle();
    await _capture(tester, 'plan-summary');

    await _tapVisible(tester, find.text('Chicken pumpkin breakfast').first);
    await _capture(tester, 'plan-summary-meal-detail');
  });

  testWidgets('captures profile and secondary flow surfaces', (tester) async {
    await _setAuditSurface(tester);
    await tester.pumpWidget(_testApp(authenticated: true));
    await tester.pumpAndSettle();

    _goTo(tester, '/profile');
    await tester.pumpAndSettle();
    await _capture(tester, 'profile');

    _goTo(tester, '/profile/edit');
    await tester.pumpAndSettle();
    await _capture(tester, 'profile-edit');

    _goTo(tester, '/pet/edit/momo');
    await tester.pumpAndSettle();
    await _capture(tester, 'pet-edit');

    final deletePet = find.widgetWithText(TextButton, '删除宠物').last;
    await _tapVisible(tester, deletePet);
    await _capture(tester, 'pet-delete-confirm');
  });

  testWidgets('captures onboarding surfaces', (tester) async {
    await _setAuditSurface(tester);
    await tester.pumpWidget(_testApp(authenticated: true));
    await tester.pumpAndSettle();

    _goTo(tester, '/onboarding/step1?from=/profile');
    await tester.pumpAndSettle();
    await _capture(tester, 'onboarding-step1');

    _goTo(tester, '/onboarding/step2?from=/profile');
    await tester.pumpAndSettle();
    await _capture(tester, 'onboarding-step2');

    _goTo(tester, '/onboarding/step3?from=/profile');
    await tester.pumpAndSettle();
    await _capture(tester, 'onboarding-step3');
  });

  testWidgets('captures weight and daily dashboard surfaces', (tester) async {
    await _setAuditSurface(tester);
    await tester.pumpWidget(_testApp(authenticated: true));
    await tester.pumpAndSettle();

    _goTo(tester, '/pet/momo/weight');
    await tester.pumpAndSettle();
    await _capture(tester, 'weight-trend');

    await _tapVisible(tester, find.widgetWithText(TextButton, '记录').last);
    await _capture(tester, 'weight-record-sheet');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    _goTo(tester, '/dashboard/daily?date=2026-06-20');
    await tester.pumpAndSettle();
    await _capture(tester, 'daily-dashboard');
  });

  testWidgets('captures auth drawer', (tester) async {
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
    if (!file.existsSync()) continue;
    final bytes = await file.readAsBytes();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(Uint8List.fromList(bytes))));
    await loader.load();
    return;
  }
}

Directory? _flutterRootFromResolvedExecutable() {
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 6; i += 1) {
    if (File('${dir.path}\\bin\\flutter.bat').existsSync()) return dir;
    dir = dir.parent;
  }
  return null;
}

void _ignoreRenderOverflowDuringCapture() {
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    final message = details.exceptionAsString();
    if (message.contains('A RenderFlex overflowed')) {
      debugPrint('[visual-audit] captured layout overflow: $message');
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
  for (var i = 0; i < 20; i += 1) {
    final exception = tester.takeException();
    if (exception == null) return;
    final message = exception.toString();
    if (message.contains('RenderFlex overflowed') ||
        message.contains('Multiple exceptions')) {
      debugPrint('[visual-audit] retained overflow evidence: $message');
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
      if (authenticated)
        tokenStoreProvider.overrideWithValue(
          _MemoryTokenStore(
            const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
          ),
        ),
    ],
    child: const RepaintBoundary(key: _captureKey, child: NutriPawMobileApp()),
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
