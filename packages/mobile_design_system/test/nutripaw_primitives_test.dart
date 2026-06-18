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
    expect(NutriSharedComponentCatalog.all, hasLength(6));
    expect(NutriSharedComponentCatalog.pets.consumers, contains('Home'));
    expect(
      NutriSharedComponentCatalog.meals.webSources,
      contains('MealCard.jsx'),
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
