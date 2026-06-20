import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_core/mobile_core.dart';
import 'package:nutripaw_mobile/auth/auth_controller.dart';
import 'package:nutripaw_mobile/features/calendar/calendar_export_service.dart';
import 'package:nutripaw_mobile/features/main_tabs/main_tab_demo_data.dart';
import 'package:nutripaw_mobile/features/plan_generation/plan_generation_notifications.dart';
import 'package:nutripaw_mobile/features/plan_generation/plan_generation_view_model.dart';
import 'package:nutripaw_mobile/main.dart';

void main() {
  setUpAll(() {
    PlanGenerationNotifications.debugSetEnabledForTests(false);
  });

  testWidgets('shows native home tab content', (tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    expect(find.text('NutriPaw'), findsOneWidget);
    expect(find.text('Today nutrition and care'), findsOneWidget);
    expect(find.text('Nutrition progress'), findsOneWidget);
    expect(find.text('Momo'), findsWidgets);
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
    await tester.pumpAndSettle();

    expect(find.text('饮食日历'), findsOneWidget);
    expect(find.text('待办'), findsWidgets);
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

    expect(find.text('Today nutrition and care'), findsOneWidget);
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

    await tester.tap(find.text('Plan').last);
    await tester.pumpAndSettle();

    expect(find.text('Plan Summary'), findsWidgets);
    expect(find.text('4 week balanced nutrition plan'), findsOneWidget);
  });

  testWidgets('legacy planning route starts preview and confirms back', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Today nutrition and care'));
    final container = ProviderScope.containerOf(context);
    container
        .read(planGenerationViewModelProvider.notifier)
        .prepareFromPlanCreate(
          pet: demoPets().first,
          specialRequirements: 'Avoid beef',
        );
    GoRouter.of(context).go('/planning');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Generating plan'), findsOneWidget);
    expect(find.text('Legacy nutrition preview flow'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(find.text('Cancel generation?'), findsOneWidget);
    expect(find.text('Keep waiting'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Leave').last);
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('secondary fullscreen routes render protected flow pages', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    _goTo(tester, '/profile/edit');
    await tester.pumpAndSettle();
    expect(find.text('Edit profile'), findsWidgets);
    expect(find.text('Save profile'), findsOneWidget);

    _goTo(tester, '/pet/edit/momo');
    await tester.pumpAndSettle();
    expect(find.text('Edit Momo'), findsOneWidget);
    expect(find.text('Delete pet'), findsOneWidget);

    _goTo(tester, '/pet/momo/weight');
    await tester.pumpAndSettle();
    expect(find.text('Weight trend'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);

    _goTo(tester, '/dashboard/daily');
    await tester.pumpAndSettle();
    expect(find.text('Daily dashboard'), findsOneWidget);
    expect(find.text('Meals'), findsWidgets);
  });

  testWidgets('onboarding preserves draft data across steps', (tester) async {
    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    _goTo(tester, '/onboarding/step1?from=/profile');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Baozi');
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, 'Next').last);
    await tester.pumpAndSettle();

    expect(find.text('Pet details'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Next').last);
    await tester.pumpAndSettle();
    expect(find.text('Health notes'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Finish onboarding').last);
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Pet profile created.'), findsOneWidget);
  });

  testWidgets('pet edit delete and weight record use native overlays', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    _goTo(tester, '/pet/edit/momo');
    await tester.pumpAndSettle();
    final deletePetButton = find.widgetWithText(TextButton, 'Delete pet').last;
    await tester.ensureVisible(deletePetButton);
    await tester.tap(deletePetButton);
    await tester.pumpAndSettle();
    expect(find.text('Delete Momo?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancel').last);
    await tester.pumpAndSettle();

    _goTo(tester, '/pet/momo/weight');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Record').last);
    await tester.pumpAndSettle();
    expect(find.text('记录体重'), findsWidgets);
    expect(find.text('保存'), findsOneWidget);
  });

  testWidgets('calendar todo sheet exposes audited scheduling fields', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    _goTo(tester, '/calendar');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '新增').last);
    await tester.pumpAndSettle();

    expect(find.text('新建待办'), findsOneWidget);
    expect(find.text('关联宠物'), findsOneWidget);
    expect(find.text('全天'), findsOneWidget);
    expect(find.text('优先级'), findsOneWidget);
    expect(find.text('分类'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '保存').last);
    await tester.pumpAndSettle();

    expect(find.text('请输入待办标题'), findsOneWidget);
  });

  testWidgets('calendar renders markers and exports selected todos', (
    tester,
  ) async {
    final exportService = _FakeCalendarExportService();
    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
        overrides: [
          calendarExportServiceProvider.overrideWithValue(exportService),
        ],
      ),
    );
    await tester.pumpAndSettle();

    _goTo(tester, '/calendar');
    await tester.pumpAndSettle();

    expect(find.text('饮食日历'), findsOneWidget);
    expect(find.text('饮食计划'), findsOneWidget);
    expect(find.text('待办'), findsWidgets);
    expect(find.text('今天'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.ios_share_rounded).last);
    await tester.pumpAndSettle();

    expect(exportService.exportedTodoCount, 2);
    expect(find.text('已发送到系统日历。'), findsOneWidget);
  });

  testWidgets('calendar detail link preserves selected date query', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    _goTo(tester, '/calendar');
    await tester.pumpAndSettle();
    final detailButton = find.widgetWithText(TextButton, '查看详情').first;
    await tester.ensureVisible(detailButton);
    await tester.tap(detailButton);
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), contains('/dashboard/daily?date='));
    expect(find.text('Daily dashboard'), findsOneWidget);
  });

  testWidgets('recipes ingredient tab exposes audited form and validation', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    _goTo(tester, '/recipes');
    await tester.pumpAndSettle();
    await tester.tap(find.text('食材库'));
    await tester.pumpAndSettle();
    expect(find.text('全部'), findsWidgets);
    expect(find.text('系统'), findsWidgets);
    expect(find.text('我的'), findsOneWidget);
    expect(find.text('新增自定义'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '新增自定义').last);
    await tester.pumpAndSettle();

    expect(find.text('添加自定义食材'), findsOneWidget);
    expect(find.text('基础信息'), findsOneWidget);
    expect(find.text('宏量营养（每 100g）'), findsOneWidget);
    expect(find.text('矿物质'), findsOneWidget);
    expect(find.text('创建食材'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '创建食材').last);
    await tester.pumpAndSettle();

    expect(find.text('请输入食材名称'), findsWidgets);
    expect(find.text('请选择大类别'), findsOneWidget);
  });

  testWidgets('daily dashboard toggles meal completion and opens plan sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    _goTo(tester, '/dashboard/daily');
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(find.text('Meal reopened.'), findsOneWidget);

    await tester.tap(find.text('Chicken pumpkin breakfast').first);
    await tester.pumpAndSettle();
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Nutrition'), findsOneWidget);
  });
}

void _goTo(WidgetTester tester, String path) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(NutriPawMobileApp)),
  );
  container.read(routerProvider).go(path);
}

String _currentLocation(WidgetTester tester) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(NutriPawMobileApp)),
  );
  return container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .uri
      .toString();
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

class _FakeCalendarExportService implements CalendarExportService {
  var exportedTodoCount = 0;

  @override
  Future<void> exportTodos({
    required List<TodoItem> todos,
    required DateTime date,
    Pet? pet,
  }) async {
    exportedTodoCount += todos.length;
  }
}
