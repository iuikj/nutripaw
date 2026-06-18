import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_core/mobile_core.dart';
import 'package:nutripaw_mobile/auth/auth_controller.dart';
import 'package:nutripaw_mobile/main.dart';

void main() {
  testWidgets('shows scaffold home content', (tester) async {
    await tester.pumpWidget(_testApp());

    expect(find.text('NutriPaw'), findsOneWidget);
    expect(find.text('API base'), findsOneWidget);
    expect(find.text('AG-UI handoff'), findsOneWidget);
  });

  testWidgets('protected tab opens auth drawer then continues target', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();

    expect(
      find.text('Sign in to view feeding schedules and todos.'),
      findsWidgets,
    );

    await tester.enterText(find.byType(TextField).at(0), 'momo@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password');
    await tester.pump();
    final signInButton = find.widgetWithText(TextButton, 'Sign in').last;
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('Monthly meals and todos will land in the page parity pass.'),
      findsOneWidget,
    );
  });

  testWidgets('protected deep link renders restricted prompt', (tester) async {
    await tester.pumpWidget(_testApp());

    _goTo(tester, '/planning/detailed');
    await tester.pumpAndSettle();

    expect(find.text('Sign in required'), findsOneWidget);
    expect(find.text('Sign in to run detailed AG-UI planning.'), findsWidgets);

    await tester.tap(find.widgetWithText(TextButton, 'Sign in').last);
    await tester.pumpAndSettle();

    expect(find.text('Mock auth'), findsNothing);
    expect(find.text('Sign in to run detailed AG-UI planning.'), findsWidgets);
  });

  testWidgets('auth drawer back steps through views before closing', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();

    final createAccountButton = find
        .widgetWithText(TextButton, 'Create an account')
        .last;
    await tester.ensureVisible(createAccountButton);
    await tester.tap(createAccountButton);
    await tester.pumpAndSettle();
    expect(find.text('Create your NutriPaw account'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Continue your pet nutrition plan'), findsOneWidget);
    expect(
      find.text('Sign in to view feeding schedules and todos.'),
      findsWidgets,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Continue your pet nutrition plan'), findsNothing);
  });

  testWidgets('/login exposes mock controls and signs in', (tester) async {
    await tester.pumpWidget(_testApp());

    _goTo(tester, '/login');
    await tester.pumpAndSettle();

    expect(find.text('Mock auth'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'momo@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password');
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, 'Sign in').last);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('API base'), findsOneWidget);
  });

  testWidgets('plan action follows completed status route', (tester) async {
    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
        overrides: [
          planShellStatusProvider.overrideWith(
            (ref) => PlanShellStatus.completed,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();

    expect(find.text('Plan Summary'), findsWidgets);
    expect(
      find.text(
        'Plan summaries stay native; detailed generation uses a WebView island.',
      ),
      findsOneWidget,
    );
  });
}

void _goTo(WidgetTester tester, String path) {
  GoRouter.of(tester.element(find.text('API base'))).go(path);
}

ProviderScope _testApp({
  SecureTokenStore? tokenStore,
  List<Override> overrides = const [],
}) {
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
      if (tokenStore != null) tokenStoreProvider.overrideWithValue(tokenStore),
      ...overrides,
    ],
    child: const NutriPawMobileApp(),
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
