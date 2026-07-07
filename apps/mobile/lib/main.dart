import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_core/mobile_core.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

export 'app_providers.dart';

import 'app_providers.dart';
import 'app_navigation.dart';
import 'auth/auth_controller.dart';
import 'auth/auth_drawer_host.dart';
import 'auth/auth_gate.dart';
import 'auth/login_page.dart';
import 'design_system_demo_page.dart';
import 'features/agui_webview/agui_webview_page.dart';
import 'features/calendar/calendar_page.dart';
import 'features/home/home_page.dart';
import 'features/plan_create/plan_create_page.dart';
import 'features/plan_generation/plan_generation_page.dart';
import 'features/plan_summary/plan_summary_page.dart';
import 'features/profile/profile_page.dart';
import 'features/recipes/recipes_page.dart';
import 'features/secondary_flows/secondary_flow_pages.dart';
import 'shared/nutri_shell.dart';

const nutriPawCjkFontFamily = 'NutriPawCjk';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final environment = await MobileEnvironment.load();

  runApp(
    ProviderScope(
      overrides: [mobileEnvironmentProvider.overrideWithValue(environment)],
      child: const NutriPawMobileApp(),
    ),
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _TabShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (context, state) => const HomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                builder: (context, state) => const PreviewableRoute(
                  title: '饮食日历',
                  contextLabel: '登录后查看饮食日程和待办。',
                  target: '/calendar',
                  child: CalendarPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/plan/create',
                builder: (context, state) => const PreviewableRoute(
                  title: '创建饮食计划',
                  contextLabel: '登录后继续创建营养计划。',
                  target: '/plan/create',
                  child: CreatePlanPage(),
                ),
              ),
              GoRoute(
                path: '/plan/summary',
                builder: (context, state) => PreviewableRoute(
                  title: '专属计划',
                  contextLabel: '登录后查看已保存的计划结果。',
                  target: '/plan/summary',
                  child: PlanSummaryPage(
                    planId:
                        state.uri.queryParameters['planId'] ??
                        state.uri.queryParameters['id'],
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/recipes',
                builder: (context, state) => const PreviewableRoute(
                  title: '食谱库',
                  contextLabel: '登录后管理饮食计划和食材库。',
                  target: '/recipes',
                  child: RecipesPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const PreviewableRoute(
                  title: '我的',
                  contextLabel: '登录后管理宠物档案和账号设置。',
                  target: '/profile',
                  child: ProfilePage(),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/design-system',
        builder: (context, state) => const DesignSystemDemoPage(),
      ),
      GoRoute(
        path: '/planning',
        builder: (context, state) => const ProtectedRoute(
          title: '正在生成计划',
          contextLabel: '登录后继续当前计划生成任务。',
          target: '/planning',
          child: PlanGenerationPage(),
        ),
      ),
      GoRoute(
        path: '/planning/detailed',
        builder: (context, state) => const ProtectedRoute(
          title: '详细规划 WebView',
          contextLabel: '登录后运行 AG-UI 详细规划。',
          target: '/planning/detailed',
          child: AguiWebViewPage(),
        ),
      ),
      GoRoute(
        path: '/onboarding/step1',
        builder: (context, state) => ProtectedRoute(
          title: '创建宠物档案',
          contextLabel: '登录后添加宠物档案。',
          target: state.uri.toString(),
          child: OnboardingStep1Page(
            referrer: state.uri.queryParameters['from'],
          ),
        ),
      ),
      GoRoute(
        path: '/onboarding/step2',
        builder: (context, state) => ProtectedRoute(
          title: '创建宠物档案',
          contextLabel: '登录后继续填写宠物档案。',
          target: state.uri.toString(),
          child: const OnboardingStep2Page(),
        ),
      ),
      GoRoute(
        path: '/onboarding/step3',
        builder: (context, state) => ProtectedRoute(
          title: '创建宠物档案',
          contextLabel: '登录后完成宠物档案。',
          target: state.uri.toString(),
          child: const OnboardingStep3Page(),
        ),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const ProtectedRoute(
          title: '编辑资料',
          contextLabel: '登录后编辑你的资料。',
          target: '/profile/edit',
          child: ProfileEditPage(),
        ),
      ),
      GoRoute(
        path: '/pet/edit/:id',
        builder: (context, state) => ProtectedRoute(
          title: '编辑宠物',
          contextLabel: '登录后编辑宠物资料。',
          target: state.uri.toString(),
          child: PetEditPage(petId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/pet/:id/weight',
        builder: (context, state) => ProtectedRoute(
          title: '体重趋势',
          contextLabel: '登录后查看体重趋势。',
          target: state.uri.toString(),
          child: WeightTrendPage(petId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/dashboard/daily',
        builder: (context, state) {
          final date = DateTime.tryParse(
            state.uri.queryParameters['date'] ?? '',
          );
          return ProtectedRoute(
            title: '每日看板',
            contextLabel: '登录后查看每日执行看板。',
            target: state.uri.toString(),
            child: DailyDashboardPage(initialDate: date),
          );
        },
      ),
    ],
  );
});

class NutriPawMobileApp extends ConsumerWidget {
  const NutriPawMobileApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'NutriPaw',
      debugShowCheckedModeBanner: false,
      theme: NutriPawTheme.light(fontFamily: nutriPawCjkFontFamily),
      darkTheme: NutriPawTheme.dark(fontFamily: nutriPawCjkFontFamily),
      builder: (context, child) {
        return NutriToastHost(
          child: AuthDrawerHost(
            router: router,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      routerConfig: router,
    );
  }
}

class _TabShell extends ConsumerWidget {
  const _TabShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final tabs = const [
      NutriBottomNavItem(path: '/', label: '主页', icon: Icons.home_rounded),
      NutriBottomNavItem(
        path: '/calendar',
        label: '日历',
        icon: Icons.calendar_month_rounded,
      ),
      NutriBottomNavItem(
        path: '/plan/create',
        label: '规划',
        icon: Icons.menu_book_rounded,
        activePaths: ['/plan/create', '/plan/summary', '/planning'],
      ),
      NutriBottomNavItem(
        path: '/recipes',
        label: '食谱',
        icon: Icons.restaurant_menu_rounded,
      ),
      NutriBottomNavItem(
        path: '/profile',
        label: '我的',
        icon: Icons.person_rounded,
      ),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NutriBottomNav(
        items: tabs,
        currentPath: location,
        onSelected: (item) {
          final target = item.path == '/plan/create'
              ? _planTarget(ref)
              : item.path;
          final branchIndex = tabs.indexOf(item);
          final auth = ref.read(authControllerProvider);
          if (target != '/' && !auth.isAuthenticated) {
            ref
                .read(authControllerProvider.notifier)
                .promptAuth(
                  target: target,
                  contextLabel: _authContextForTarget(target),
                );
            return;
          }
          if (target == item.path) {
            navigationShell.goBranch(
              branchIndex,
              initialLocation: branchIndex == navigationShell.currentIndex,
            );
            return;
          }
          context.go(target);
        },
      ),
    );
  }
}

String _planTarget(WidgetRef ref) {
  return switch (ref.read(planShellStatusProvider)) {
    PlanShellStatus.idle => '/plan/create',
    PlanShellStatus.generating => '/planning',
    PlanShellStatus.completed => '/plan/summary',
  };
}

String _authContextForTarget(String target) {
  if (target.startsWith('/calendar')) {
    return '登录后查看饮食日程和待办。';
  }
  if (target.startsWith('/recipes')) {
    return '登录后管理饮食计划和食材库。';
  }
  if (target.startsWith('/plan/summary')) {
    return '登录后查看已保存的计划结果。';
  }
  if (target.startsWith('/plan') || target.startsWith('/planning')) {
    return '登录后继续创建营养计划。';
  }
  if (target.startsWith('/profile')) {
    return '登录后管理宠物档案和账号设置。';
  }
  return '登录后继续。';
}
