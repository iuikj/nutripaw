import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:nutripaw_mobile/features/agui_webview/agui_webview_bridge_state.dart';

void main() {
  test('builds the web AG-UI pending payload shape from a pet', () {
    final handoff = AguiWebViewHandoff.fromPet(
      pet: const Pet(
        id: 'pet-1',
        name: 'Momo',
        type: 'dog',
        breed: 'Shiba',
        age: 24,
        weight: 8.5,
        healthStatus: 'Sensitive stomach',
        specialRequirements: 'low fat',
        allergens: ['beef'],
        healthIssues: ['pancreatitis risk'],
      ),
      specialRequirements: 'avoid beef',
    );

    final payload = jsonDecode(handoff.toSessionStorageValue());

    expect(payload['pet_id'], 'pet-1');
    expect(payload['pet_name'], 'Momo');
    expect(payload['special_requirements'], 'avoid beef');
    expect(payload['pet_information']['pet_type'], 'dog');
    expect(payload['pet_information']['pet_breed'], 'Shiba');
    expect(payload['pet_information']['pet_age'], 24);
    expect(payload['pet_information']['pet_weight'], 8.5);
    expect(payload['pet_information']['health_status'], 'Sensitive stomach');
    expect(payload['pet_information']['special_requirements'], 'avoid beef');
    expect(payload['pet_information']['allergens'], ['beef']);
    expect(payload['pet_information']['health_issues'], ['pancreatitis risk']);
  });
}
