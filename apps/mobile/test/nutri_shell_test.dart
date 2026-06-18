import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_design_system/mobile_design_system.dart';
import 'package:nutripaw_mobile/shared/nutri_shell.dart';

void main() {
  const tabs = [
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

  test('bottom nav requires exactly five slots', () {
    expect(
      () => NutriBottomNav(
        items: tabs.take(4).toList(),
        currentPath: '/',
        onSelected: (_) {},
      ),
      throwsAssertionError,
    );
  });

  testWidgets('bottom nav hides while keyboard is open', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            viewInsets: EdgeInsets.only(bottom: 280),
          ),
          child: Scaffold(
            bottomNavigationBar: NutriBottomNav(
              items: tabs,
              currentPath: '/',
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsNothing);
    expect(find.byType(NutriBottomNav), findsOneWidget);
  });

  testWidgets('bottom nav reports selected tab taps', (tester) async {
    NutriBottomNavItem? selected;

    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: Scaffold(
          bottomNavigationBar: NutriBottomNav(
            items: tabs,
            currentPath: '/recipes',
            onSelected: (item) => selected = item,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Plan'));
    await tester.pump();

    expect(selected?.label, 'Plan');
    final selectedRecipesIcon = tester.widget<Icon>(
      find.descendant(
        of: find.widgetWithIcon(InkWell, Icons.restaurant_menu_rounded),
        matching: find.byIcon(Icons.restaurant_menu_rounded),
      ),
    );
    expect(selectedRecipesIcon.color, NutriPawColors.primary);
  });

  testWidgets('header applies safe-area top spacing and renders slots', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            padding: EdgeInsets.only(top: 24),
          ),
          child: const Scaffold(
            body: NutriHeader(
              title: 'Profile',
              subtitle: 'Manage pets',
              right: NutriBadge(label: 'Demo'),
              bottom: Text('Bottom slot'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Manage pets'), findsOneWidget);
    expect(find.text('Demo'), findsOneWidget);
    expect(find.text('Bottom slot'), findsOneWidget);

    final headerPadding = tester.widget<Padding>(
      find
          .descendant(
            of: find.byType(NutriHeader),
            matching: find.byType(Padding),
          )
          .first,
    );
    expect(headerPadding.padding, const EdgeInsets.fromLTRB(12, 36, 16, 12));
  });
}
