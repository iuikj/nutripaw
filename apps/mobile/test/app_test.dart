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

    expect(find.text('计划用于'), findsOneWidget);
    expect(find.text('日历'), findsWidgets);
    expect(find.text('营养进度'), findsOneWidget);
    expect(find.text('小鸡毛'), findsWidgets);
  });

  testWidgets('uses bundled CJK font family in app theme', (tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.text('营养进度'));
    expect(
      Theme.of(context).textTheme.bodyMedium?.fontFamily,
      nutriPawCjkFontFamily,
    );
  });

  testWidgets('home calendar expands and meal details open', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('展开月历'));
    await tester.pumpAndSettle();

    expect(find.text('饮食计划'), findsOneWidget);
    expect(find.text('今天'), findsOneWidget);

    await tester.tap(find.textContaining('富含Omega-3').first);
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Nutrition'), findsOneWidget);
  });

  testWidgets('home weight actions route and open record sheet', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final weightTrendButton = find.widgetWithText(TextButton, '体重趋势').last;
    await tester.ensureVisible(weightTrendButton);
    await tester.tap(weightTrendButton);
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/pet/momo/weight');
    expect(find.text('体重曲线'), findsOneWidget);

    _goTo(tester, '/');
    await tester.pumpAndSettle();
    final recordWeightButton = find.widgetWithText(TextButton, '记录体重').last;
    await tester.ensureVisible(recordWeightButton);
    await tester.tap(recordWeightButton);
    await tester.pumpAndSettle();

    expect(find.text('记录体重'), findsWidgets);
    expect(find.text('保存'), findsOneWidget);
  });

  testWidgets('protected tab opens auth drawer then continues target', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());

    await tester.tap(find.text('日历').last);
    await tester.pumpAndSettle();

    expect(find.text('登录后查看饮食日程和待办。'), findsWidgets);

    await tester.enterText(find.byType(TextField).at(0), 'momo@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password');
    await tester.pump();
    final signInButton = find.widgetWithText(TextButton, '继续').last;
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

    expect(find.text('需要登录'), findsOneWidget);
    expect(find.text('登录后运行 AG-UI 详细规划。'), findsWidgets);

    await tester.tap(find.widgetWithText(TextButton, '登录').last);
    await tester.pumpAndSettle();

    expect(find.text('Mock 登录'), findsNothing);
    expect(find.text('登录后运行 AG-UI 详细规划。'), findsWidgets);
  });

  testWidgets('auth drawer back steps through views before closing', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());

    await tester.tap(find.text('日历').last);
    await tester.pumpAndSettle();

    final createAccountButton = find
        .widgetWithText(TextButton, '还没有账号？创建账号')
        .last;
    await tester.ensureVisible(createAccountButton);
    await tester.tap(createAccountButton);
    await tester.pumpAndSettle();
    expect(find.text('创建你的宠物档案空间'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('继续你的宠物营养规划'), findsOneWidget);
    expect(find.text('登录后查看饮食日程和待办。'), findsWidgets);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('继续你的宠物营养规划'), findsNothing);
  });

  testWidgets('/login exposes mock controls and signs in', (tester) async {
    await tester.pumpWidget(_testApp());

    _goTo(tester, '/login');
    await tester.pumpAndSettle();

    expect(find.text('Mock 登录'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'momo@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password');
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, '继续').last);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('营养进度'), findsOneWidget);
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

    await tester.tap(find.text('规划').last);
    await tester.pumpAndSettle();

    expect(find.text('专属计划'), findsWidgets);
    expect(find.text('暂无计划数据'), findsOneWidget);
  });

  testWidgets('plan summary supports week guidance meal and save actions', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _testApp(
        tokenStore: _MemoryTokenStore(
          const AuthTokens(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    _goTo(tester, '/plan/summary?planId=plan-momo-active');
    await tester.pumpAndSettle();

    expect(find.text('专属计划'), findsWidgets);
    expect(find.text('周计划'), findsOneWidget);
    expect(find.text('营养概览'), findsOneWidget);
    expect(find.text('规划原则'), findsOneWidget);

    await tester.tap(find.text('喂养建议'));
    await tester.pumpAndSettle();
    expect(find.textContaining('每周复盘体重趋势'), findsOneWidget);

    await tester.tap(find.text('第 2 天'));
    await tester.pumpAndSettle();
    expect(find.text('火鸡胡萝卜晚餐'), findsOneWidget);

    await tester.tap(find.text('火鸡胡萝卜晚餐'));
    await tester.pumpAndSettle();
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Nutrition'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    final saveButton = find.byKey(const Key('plan-summary-save-apply'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('计划已保存并应用。'), findsOneWidget);

    final retryButton = find.byKey(const Key('plan-summary-retry-create'));
    await tester.ensureVisible(retryButton);
    await tester.tap(retryButton);
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/plan/create');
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

    final context = tester.element(find.text('营养进度'));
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
    expect(find.text('编辑个人资料'), findsWidgets);
    expect(find.text('保存修改'), findsOneWidget);

    _goTo(tester, '/pet/edit/momo');
    await tester.pumpAndSettle();
    expect(find.text('编辑 小鸡毛'), findsOneWidget);
    expect(find.text('删除宠物'), findsOneWidget);

    _goTo(tester, '/pet/momo/weight');
    await tester.pumpAndSettle();
    expect(find.text('体重曲线'), findsOneWidget);
    expect(find.text('90 天'), findsOneWidget);
    expect(find.text('记录历史'), findsOneWidget);

    _goTo(tester, '/dashboard/daily');
    await tester.pumpAndSettle();
    expect(find.text('每日看板'), findsOneWidget);
    expect(find.text('餐食'), findsWidgets);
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
    await tester.tap(find.widgetWithText(TextButton, '下一步').last);
    await tester.pumpAndSettle();

    expect(find.text('宠物信息'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '下一步').last);
    await tester.pumpAndSettle();
    expect(find.text('健康备注'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '完成档案').last);
    await tester.pumpAndSettle();
    expect(find.text('我的'), findsWidgets);
    expect(find.text('宠物档案已创建。'), findsOneWidget);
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
    final deletePetButton = find.widgetWithText(TextButton, '删除宠物').last;
    await tester.ensureVisible(deletePetButton);
    await tester.tap(deletePetButton);
    await tester.pumpAndSettle();
    expect(find.text('删除 小鸡毛？'), findsOneWidget);
    await tester.tap(find.text('取消').last);
    await tester.pumpAndSettle();

    _goTo(tester, '/pet/momo/weight');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton).last);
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
    expect(find.text('每日看板'), findsOneWidget);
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
    expect(find.text('我的'), findsWidgets);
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
    expect(find.text('餐食已重新打开。'), findsOneWidget);

    await tester.tap(find.text('富含Omega-3的清晨鲑鱼餐').first);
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
