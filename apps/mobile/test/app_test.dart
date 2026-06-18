import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_core/mobile_core.dart';
import 'package:nutripaw_mobile/main.dart';

void main() {
  testWidgets('shows scaffold home content', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mobileEnvironmentProvider.overrideWithValue(
            const MobileEnvironment(
              apiBaseUrl: 'http://localhost:8000/api/v1',
              aguiBaseUrl: 'http://localhost:8000',
              aguiAgentName: 'v2agent',
              allowLocalHttp: true,
            ),
          ),
        ],
        child: NutriPawMobileApp(),
      ),
    );

    expect(find.text('NutriPaw'), findsOneWidget);
    expect(find.text('API base'), findsOneWidget);
    expect(find.text('AG-UI handoff'), findsOneWidget);
  });
}
