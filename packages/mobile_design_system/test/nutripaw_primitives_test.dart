import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

void main() {
  test('primitive catalog records the interaction layer', () {
    expect(NutriPrimitiveCatalog.all, hasLength(9));
    expect(NutriPrimitiveCatalog.toast.webReference, contains('toast.jsx'));
    expect(
      NutriPrimitiveCatalog.fields.flutterContract,
      contains('Field wrappers own'),
    );
    expect(
      NutriPrimitiveCatalog.markdown.flutterContract,
      contains('Markdown renderer'),
    );
  });

  test('shared component catalog records page consumers', () {
    expect(NutriSharedComponentCatalog.all, hasLength(10));
    expect(NutriSharedComponentCatalog.pets.consumers, contains('Home'));
    expect(
      NutriSharedComponentCatalog.meals.webSources,
      contains('MealCard.jsx'),
    );
    expect(
      NutriSharedComponentCatalog.weightTrendVisuals.status,
      NutriSharedComponentStatus.deferred,
    );
    expect(
      NutriSharedComponentCatalog.weightTrendVisuals.deferredReason,
      contains('weight trend page parity'),
    );
  });

  testWidgets('field wrapper renders label and error text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: NutriTextField(
              label: 'Pet name',
              hintText: 'Momo',
              errorText: 'Name is required',
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pet name'), findsOneWidget);
    expect(find.text('Name is required'), findsOneWidget);
  });

  testWidgets('loading fields disable input and show spinner', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: NutriTextField(label: 'Pet name', loading: true),
          ),
        ),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('web parity scope tightens buttons and compact fields render', (
    tester,
  ) async {
    String selected = 'plans';

    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: NutriPawVisualVariantScope(
          variant: NutriPawVisualVariant.webParity,
          child: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const NutriButton(
                        onPressed: null,
                        child: Text('Parity button'),
                      ),
                      const NutriTextField(
                        label: 'Calories',
                        density: NutriFieldDensity.compact,
                      ),
                      NutriSegmentedControl<String>(
                        value: selected,
                        options: const [
                          NutriSegmentedOption(
                            value: 'plans',
                            label: '食谱',
                            icon: Icons.menu_book_rounded,
                          ),
                          NutriSegmentedOption(
                            value: 'ingredients',
                            label: '食材库',
                            icon: Icons.inventory_2_rounded,
                          ),
                        ],
                        onChanged: (value) => setState(() => selected = value),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Parity button'), findsOneWidget);
    expect(find.text('Calories'), findsOneWidget);
    expect(find.text('食材库'), findsOneWidget);

    await tester.tap(find.text('食材库'));
    await tester.pumpAndSettle();

    expect(selected, 'ingredients');
  });

  testWidgets('OTP field distributes pasted digits', (tester) async {
    var value = '';

    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: NutriOtpField(
              length: 6,
              onChanged: (nextValue) => value = nextValue,
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).first, '123456');
    await tester.pump();

    expect(value, '123456');
    expect(find.text('1'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
  });

  testWidgets('toast host deduplicates repeated semantic messages', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: NutriToastHost(
          child: Scaffold(
            body: Builder(
              builder: (context) {
                return Center(
                  child: NutriButton(
                    onPressed: () {
                      NutriToast.show(
                        context,
                        'Saved meal',
                        variant: NutriToastVariant.success,
                        id: 'save',
                      );
                      NutriToast.show(
                        context,
                        'Saved meal',
                        variant: NutriToastVariant.success,
                        id: 'save',
                      );
                    },
                    child: const Text('Show toast'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show toast'));
    await tester.pump();
    await tester.pump(NutriPawMotion.control);

    expect(find.text('Saved meal'), findsOneWidget);
    expect(find.text('x2'), findsOneWidget);
  });

  testWidgets('busy sheet swallows Android back', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Center(
                child: NutriButton(
                  onPressed: () {
                    showNutriSheet<void>(
                      context: context,
                      title: 'Busy sheet',
                      busy: true,
                      builder: (_) => const Text('Submitting'),
                    );
                  },
                  child: const Text('Open sheet'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Busy sheet'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Busy sheet'), findsOneWidget);
    expect(find.text('Submitting'), findsOneWidget);
  });

  testWidgets('sheet applies keyboard view inset padding', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            viewInsets: EdgeInsets.only(bottom: 240),
            viewPadding: EdgeInsets.only(bottom: 24),
          ),
          child: const Material(
            child: NutriSheet(
              title: 'Keyboard sheet',
              child: NutriTextField(label: 'Weight'),
            ),
          ),
        ),
      ),
    );

    final animatedPadding = tester.widget<AnimatedPadding>(
      find.byType(AnimatedPadding),
    );
    expect(animatedPadding.padding, const EdgeInsets.only(bottom: 240));
  });

  testWidgets('draggable sheet keeps sticky footer actions visible', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Center(
                child: NutriButton(
                  onPressed: () {
                    showNutriSheet<void>(
                      context: context,
                      title: 'Long sheet',
                      draggable: true,
                      actions: [
                        const NutriSheetCloseButton(),
                        NutriButton(
                          onPressed: () {},
                          child: const Text('Save'),
                        ),
                      ],
                      builder: (_) => Column(
                        children: [
                          for (var index = 0; index < 24; index++)
                            Text('Field $index'),
                        ],
                      ),
                    );
                  },
                  child: const Text('Open long sheet'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open long sheet'));
    await tester.pumpAndSettle();

    expect(find.byType(DraggableScrollableSheet), findsOneWidget);
    expect(find.text('Long sheet'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Save'), findsOneWidget);
  });

  testWidgets('web parity sheet opens above nested shell footer', (
    tester,
  ) async {
    var footerTaps = 0;
    const footerKey = ValueKey('shell-footer');

    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: NutriPawVisualVariantScope(
          variant: NutriPawVisualVariant.webParity,
          child: Scaffold(
            body: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (nestedContext) => Scaffold(
                  body: Center(
                    child: NutriButton(
                      onPressed: () {
                        showNutriSheet<void>(
                          context: nestedContext,
                          title: 'Nested sheet',
                          actions: [
                            const NutriSheetCloseButton(),
                            NutriButton(
                              onPressed: () {},
                              child: const Text('Save'),
                            ),
                          ],
                          builder: (_) => const Text('Sheet body'),
                        );
                      },
                      child: const Text('Open nested sheet'),
                    ),
                  ),
                ),
              ),
            ),
            bottomNavigationBar: SizedBox(
              key: footerKey,
              height: 72,
              child: TextButton(
                onPressed: () {
                  footerTaps += 1;
                },
                child: const Text('Shell footer'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open nested sheet'));
    await tester.pumpAndSettle();

    expect(find.text('Nested sheet'), findsOneWidget);

    await tester.tapAt(tester.getCenter(find.byKey(footerKey)));
    await tester.pumpAndSettle();

    expect(footerTaps, isZero);
  });

  testWidgets('weight record sheet validates missing weight in sticky footer', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Center(
                child: NutriButton(
                  onPressed: () {
                    showNutriWeightRecordSheet(
                      context: context,
                      petName: 'Momo',
                      petSubtitle: 'Corgi',
                    );
                  },
                  child: const Text('Open weight sheet'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open weight sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Momo · Corgi'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '保存'));
    await tester.pumpAndSettle();

    expect(find.text('请输入有效体重'), findsOneWidget);
  });

  testWidgets('confirm dialog blocks pop while pending', (tester) async {
    final completer = Completer<bool>();

    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Center(
                child: NutriButton(
                  onPressed: () {
                    showNutriConfirmDialog(
                      context: context,
                      title: 'Delete draft?',
                      message: 'This cannot be undone.',
                      confirmLabel: 'Delete',
                      destructive: true,
                      onConfirm: () => completer.future,
                    );
                  },
                  child: const Text('Open dialog'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Delete draft?'), findsOneWidget);

    completer.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('Delete draft?'), findsNothing);
  });

  testWidgets('action sheet selects an enabled action and closes', (
    tester,
  ) async {
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Center(
                child: NutriButton(
                  onPressed: () {
                    showNutriActionSheet(
                      context: context,
                      title: 'Pet actions',
                      actions: [
                        NutriActionItem(
                          label: 'Rename',
                          onSelected: () => selected = 'rename',
                        ),
                        NutriActionItem(
                          label: 'Delete',
                          destructive: true,
                          onSelected: () => selected = 'delete',
                        ),
                      ],
                    );
                  },
                  child: const Text('Open actions'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();

    expect(selected, 'rename');
    expect(find.text('Pet actions'), findsNothing);
  });

  testWidgets('wheel picker returns the initial option when confirmed', (
    tester,
  ) async {
    int? selected;

    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Center(
                child: NutriButton(
                  onPressed: () async {
                    selected = await showNutriWheelPicker<int>(
                      context: context,
                      title: 'Calories',
                      initialValue: 200,
                      options: const [
                        NutriPickerOption(value: 100, label: '100 kcal'),
                        NutriPickerOption(value: 200, label: '200 kcal'),
                      ],
                    );
                  },
                  child: const Text('Open picker'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(selected, 200);
  });

  testWidgets('preview wrapper supplies a themed Material surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      const NutriPreviewApp(
        child: NutriButton(onPressed: null, child: Text('Preview button')),
      ),
    );

    expect(find.text('Preview button'), findsOneWidget);
    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(NutriButton),
        matching: find.byType(Material),
      ),
    );
    expect(material.color, isNotNull);
  });

  testWidgets('shared product components render stable states', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: Scaffold(
          body: ListView(
            children: const [
              NutriMetricCard(label: 'Calories', value: '428', progress: 0.7),
              NutriPetCard(
                pet: NutriPetOption(
                  id: 'momo',
                  name: 'Momo',
                  subtitle: 'Adult corgi',
                ),
                isSelected: true,
              ),
              NutriMealCard(
                title: 'Chicken rice bowl',
                mealType: 'Dinner',
                calories: '428 kcal',
                completed: true,
              ),
              NutriIngredientCard(
                name: 'Chicken breast',
                category: 'Protein',
                subtitle: 'Lean protein',
              ),
              NutriInlineAlert(message: 'Profile is incomplete'),
              NutriStepIndicator(totalSteps: 3, currentStep: 2),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Calories'), findsOneWidget);
    expect(find.text('Momo'), findsOneWidget);
    expect(find.text('Current'), findsOneWidget);
    expect(find.text('Chicken rice bowl'), findsOneWidget);
    expect(find.text('Chicken breast'), findsOneWidget);
    expect(find.text('Profile is incomplete'), findsOneWidget);
  });

  testWidgets('markdown wrapper renders themed rich content', (tester) async {
    Uri? tappedUri;

    await tester.pumpWidget(
      MaterialApp(
        theme: NutriPawTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: NutriMarkdown(
              data: '''
# NutriPaw plan

Momo needs **gentle protein** and `pumpkin`.

- Breakfast
- Dinner

[Open plan](https://example.com/plan)
''',
              onTapUri: (uri) => tappedUri = uri,
            ),
          ),
        ),
      ),
    );

    expect(find.text('NutriPaw plan'), findsOneWidget);
    expect(find.textContaining('Momo needs'), findsOneWidget);
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('Dinner'), findsOneWidget);
    expect(find.text('Open plan'), findsOneWidget);

    await tester.tap(find.text('Open plan'));
    await tester.pump();

    expect(tappedUri, Uri.parse('https://example.com/plan'));
  });
}
