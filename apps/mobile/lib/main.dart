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
import 'features/calendar/calendar_page.dart';
import 'features/home/home_page.dart';
import 'features/plan_create/plan_create_page.dart';
import 'features/plan_summary/plan_summary_page.dart';
import 'features/profile/profile_page.dart';
import 'features/recipes/recipes_page.dart';
import 'shared/nutri_shell.dart';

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
                  title: 'Calendar',
                  contextLabel: 'Sign in to view feeding schedules and todos.',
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
                  title: 'Create Plan',
                  contextLabel:
                      'Sign in to continue creating a nutrition plan.',
                  target: '/plan/create',
                  child: CreatePlanPage(),
                ),
              ),
              GoRoute(
                path: '/plan/summary',
                builder: (context, state) => PreviewableRoute(
                  title: 'Plan Summary',
                  contextLabel: 'Sign in to view saved plan results.',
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
                  title: 'Recipes',
                  contextLabel: 'Sign in to manage diet plans and ingredients.',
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
                  title: 'Profile',
                  contextLabel:
                      'Sign in to manage pet profiles and account settings.',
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
          title: 'Planning',
          contextLabel: 'Sign in to continue the current generation run.',
          target: '/planning',
          child: _PlaceholderPage(
            title: 'Planning',
            subtitle:
                'Legacy generation progress will land in its page parity pass.',
            icon: Icons.hourglass_top_rounded,
          ),
        ),
      ),
      GoRoute(
        path: '/planning/detailed',
        builder: (context, state) => const ProtectedRoute(
          title: 'Detailed Plan WebView',
          contextLabel: 'Sign in to run detailed AG-UI planning.',
          target: '/planning/detailed',
          child: _PlaceholderPage(
            title: 'Detailed Plan WebView',
            subtitle:
                'Bridge implementation is tracked by the AG-UI WebView task.',
            icon: Icons.web_asset_rounded,
          ),
        ),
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
      theme: NutriPawTheme.light(),
      darkTheme: NutriPawTheme.dark(),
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
      NutriBottomNavItem(path: '/', label: 'Home', icon: Icons.home_rounded),
      NutriBottomNavItem(
        path: '/calendar',
        label: 'Calendar',
        icon: Icons.calendar_month_rounded,
      ),
      NutriBottomNavItem(
        path: '/plan/create',
        label: 'Plan',
        icon: Icons.auto_awesome_rounded,
        activePaths: ['/plan/create', '/plan/summary', '/planning'],
      ),
      NutriBottomNavItem(
        path: '/recipes',
        label: 'Recipes',
        icon: Icons.restaurant_menu_rounded,
      ),
      NutriBottomNavItem(
        path: '/profile',
        label: 'Profile',
        icon: Icons.person_rounded,
      ),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NutriBottomNav(
        items: tabs,
        currentPath: location,
        onSelected: (item) {
          final target = item.label == 'Plan' ? _planTarget(ref) : item.path;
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
    return 'Sign in to view feeding schedules and todos.';
  }
  if (target.startsWith('/recipes')) {
    return 'Sign in to manage diet plans and ingredients.';
  }
  if (target.startsWith('/plan/summary')) {
    return 'Sign in to view saved plan results.';
  }
  if (target.startsWith('/plan') || target.startsWith('/planning')) {
    return 'Sign in to continue creating a nutrition plan.';
  }
  if (target.startsWith('/profile')) {
    return 'Sign in to manage pet profiles and account settings.';
  }
  return 'Sign in to continue.';
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return NutriScaffold(
      scrollable: false,
      header: NutriHeader(title: title),
      body: Center(
        child: NutriPawCard(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 48, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
