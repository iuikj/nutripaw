import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_api/mobile_api.dart';

void main() {
  test('parses backend envelope', () {
    final envelope = ApiEnvelope.fromJson<String>(
      const {
        'code': 0,
        'message': 'ok',
        'data': 'healthy',
      },
      (value) => value! as String,
    );

    expect(envelope.isSuccess, isTrue);
    expect(envelope.data, 'healthy');
  });
}
