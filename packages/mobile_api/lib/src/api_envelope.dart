class ApiEnvelope<T> {
  const ApiEnvelope({
    required this.code,
    required this.message,
    required this.data,
  });

  final int code;
  final String message;
  final T? data;

  bool get isSuccess => code == 0;

  static ApiEnvelope<T> fromJson<T>(
    Map<String, dynamic> json,
    T Function(Object? value) readData,
  ) {
    return ApiEnvelope<T>(
      code: json['code'] as int? ?? -1,
      message: json['message'] as String? ?? 'Unknown response',
      data: json.containsKey('data') ? readData(json['data']) : null,
    );
  }
}

class ApiEnvelopeException implements Exception {
  const ApiEnvelopeException(this.message, {this.code});

  final String message;
  final int? code;

  @override
  String toString() {
    if (code == null) {
      return message;
    }
    return '[$code] $message';
  }
}
