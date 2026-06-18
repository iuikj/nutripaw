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
      ShellRoute(
        builder: (context, state, child) {
          return _TabShell(child: child);
        },
        routes: [
          GoRoute(path: '/', builder: (context, state) => const _HomePage()),
          GoRoute(
            path: '/calendar',
            builder: (context, state) => const PreviewableRoute(
              title: 'Calendar',
              contextLabel: 'Sign in to view feeding schedules and todos.',
              target: '/calendar',
              child: _PlaceholderPage(
                title: 'Calendar',
                subtitle:
                    'Monthly meals and todos will land in the page parity pass.',
                icon: Icons.calendar_month_rounded,
              ),
            ),
          ),
          GoRoute(
            path: '/plan/create',
            builder: (context, state) => const PreviewableRoute(
              title: 'Create Plan',
              contextLabel: 'Sign in to continue creating a nutrition plan.',
              target: '/plan/create',
              child: _PlaceholderPage(
                title: 'Create Plan',
                subtitle:
                    'Plan creation will reuse shared fields, pickers, and pet selectors.',
                icon: Icons.add_circle_rounded,
              ),
            ),
          ),
          GoRoute(
            path: '/plan/summary',
            builder: (context, state) => const PreviewableRoute(
              title: 'Plan Summary',
              contextLabel: 'Sign in to view saved plan results.',
              target: '/plan/summary',
              child: _PlaceholderPage(
                title: 'Plan Summary',
                subtitle:
                    'Plan summaries stay native; detailed generation uses a WebView island.',
                icon: Icons.fact_check_rounded,
              ),
            ),
          ),
          GoRoute(
            path: '/recipes',
            builder: (context, state) => const PreviewableRoute(
              title: 'Recipes',
              contextLabel: 'Sign in to manage diet plans and ingredients.',
              target: '/recipes',
              child: _PlaceholderPage(
                title: 'Recipes',
                subtitle:
                    'Ingredients and saved plans will use shared cards and filters.',
                icon: Icons.restaurant_menu_rounded,
              ),
            ),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const PreviewableRoute(
              title: 'Profile',
              contextLabel:
                  'Sign in to manage pet profiles and account settings.',
              target: '/profile',
              child: _PlaceholderPage(
                title: 'Profile',
                subtitle:
                    'Profile, pets, and settings will reuse product cards.',
                icon: Icons.person_rounded,
              ),
            ),
          ),
          GoRoute(
            path: '/design-system',
            builder: (context, state) => const DesignSystemDemoPage(),
          ),
        ],
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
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
  const _TabShell({required this.child});

  final Widget child;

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
      body: SafeArea(child: child),
      bottomNavigationBar: NutriBottomNav(
        items: tabs,
        currentPath: location,
        onSelected: (item) {
          final target = item.label == 'Plan' ? _planTarget(ref) : item.path;
          if (target == '/') {
            context.go(target);
            return;
          }
          final auth = ref.read(authControllerProvider);
          if (!auth.isAuthenticated) {
            ref
                .read(authControllerProvider.notifier)
                .promptAuth(
                  target: target,
                  contextLabel: _authContextForTarget(target),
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

class _HomePage extends ConsumerWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final environment = ref.watch(mobileEnvironmentProvider);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('NutriPaw', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Flutter Android scaffold is connected to the shared API, core, and design-system packages.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        NutriPawCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('API base', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              SelectableText(environment.apiBaseUrl),
            ],
          ),
        ),
        const SizedBox(height: 12),
        NutriPawCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AG-UI handoff', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              SelectableText(environment.detailedPlanningUri.toString()),
            ],
          ),
        ),
        const SizedBox(height: 12),
        NutriPawCard(
          child: Row(
            children: [
              Icon(Icons.widgets_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              const Expanded(child: Text('Design system primitives')),
              NutriButton(
                variant: NutriButtonVariant.outline,
                size: NutriButtonSize.small,
                onPressed: () => context.go('/design-system'),
                child: const Text('Open'),
              ),
            ],
          ),
        ),
      ],
    );
  }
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
