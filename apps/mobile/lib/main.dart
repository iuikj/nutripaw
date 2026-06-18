import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_core/mobile_core.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final environment = await MobileEnvironment.load();

  runApp(
    ProviderScope(
      overrides: [
        mobileEnvironmentProvider.overrideWithValue(environment),
      ],
      child: const NutriPawMobileApp(),
    ),
  );
}

final mobileEnvironmentProvider = Provider<MobileEnvironment>(
  (ref) => throw UnimplementedError('MobileEnvironment must be provided'),
);

final tokenStoreProvider = Provider<SecureTokenStore>(
  (ref) => const SecureTokenStore(),
);

final apiClientProvider = Provider<NutriPawApiClient>((ref) {
  final dio = DioFactory(
    environment: ref.watch(mobileEnvironmentProvider),
    tokenStore: ref.watch(tokenStoreProvider),
  ).create();

  return NutriPawApiClient(NutriPawRestClient(dio));
});

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return _TabShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const _HomePage(),
          ),
          GoRoute(
            path: '/pets',
            builder: (context, state) => const _PlaceholderPage(
              title: 'Pets',
              subtitle: 'Pet profiles will land here after the page inventory.',
              icon: Icons.pets_rounded,
            ),
          ),
          GoRoute(
            path: '/plans',
            builder: (context, state) => const _PlaceholderPage(
              title: 'Plans',
              subtitle: 'Plan summaries stay native; detailed generation uses a WebView island.',
              icon: Icons.restaurant_menu_rounded,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/planning/detailed',
        builder: (context, state) => const _PlaceholderPage(
          title: 'Detailed Plan WebView',
          subtitle: 'Bridge implementation is tracked by the AG-UI WebView task.',
          icon: Icons.web_asset_rounded,
        ),
      ),
    ],
  );
});

class NutriPawMobileApp extends ConsumerWidget {
  const NutriPawMobileApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'NutriPaw',
      theme: NutriPawTheme.light(),
      darkTheme: NutriPawTheme.dark(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

class _TabShell extends StatelessWidget {
  const _TabShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final tabs = const [
      _TabDestination('/', 'Home', Icons.home_rounded),
      _TabDestination('/pets', 'Pets', Icons.pets_rounded),
      _TabDestination('/plans', 'Plans', Icons.restaurant_menu_rounded),
    ];

    return Scaffold(
      body: SafeArea(child: child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabs.indexWhere((tab) => tab.path == location).clamp(0, 2),
        onDestinationSelected: (index) => context.go(tabs[index].path),
        destinations: [
          for (final tab in tabs)
            NavigationDestination(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
    );
  }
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

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: NutriPawCard(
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

class _TabDestination {
  const _TabDestination(this.path, this.label, this.icon);

  final String path;
  final String label;
  final IconData icon;
}
