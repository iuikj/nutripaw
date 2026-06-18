import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_core/mobile_core.dart';

void main() {
  test('uses emulator-friendly defaults', () async {
    final environment = await MobileEnvironment.load();

    expect(environment.apiBaseUrl, 'http://10.0.2.2:8000/api/v1');
    expect(environment.aguiBaseUrl, 'http://10.0.2.2:8000');
    expect(environment.aguiAgentName, 'v2agent');
    expect(environment.detailedPlanningUri.path, '/planning/detailed');
  });
}
