import 'api_envelope.dart';
import 'models/task_status_dto.dart';
import 'rest_client.dart';

class NutriPawApiClient {
  const NutriPawApiClient(this._restClient);

  final NutriPawRestClient _restClient;

  Future<TaskStatusDto> getTask(String taskId) async {
    final envelope = ApiEnvelope.fromJson<TaskStatusDto>(
      _readEnvelope(await _restClient.getTask(taskId)),
      (value) => TaskStatusDto.fromJson(value as Map<String, dynamic>),
    );
    return _requireData(envelope);
  }

  Future<String> confirmPlan(String planId) async {
    final envelope = ApiEnvelope.fromJson<Map<String, dynamic>>(
      _readEnvelope(await _restClient.confirmPlan(planId)),
      (value) => value as Map<String, dynamic>,
    );
    final data = _requireData(envelope);
    return data['plan_id'] as String? ?? planId;
  }

  T _requireData<T>(ApiEnvelope<T> envelope) {
    if (!envelope.isSuccess) {
      throw ApiEnvelopeException(envelope.message, code: envelope.code);
    }

    final data = envelope.data;
    if (data == null) {
      throw ApiEnvelopeException('Response data is empty', code: envelope.code);
    }

    return data;
  }

  Map<String, dynamic> _readEnvelope(dynamic response) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw const ApiEnvelopeException('Response is not a JSON object');
  }
}
