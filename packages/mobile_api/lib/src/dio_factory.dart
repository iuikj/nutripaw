import 'package:dio/dio.dart';
import 'package:mobile_core/mobile_core.dart';

class DioFactory {
  const DioFactory({
    required this.environment,
    required this.tokenStore,
  });

  final MobileEnvironment environment;
  final SecureTokenStore tokenStore;

  Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: environment.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: const {
          Headers.contentTypeHeader: Headers.jsonContentType,
          Headers.acceptHeader: Headers.jsonContentType,
        },
      ),
    );

    dio.interceptors.add(_AuthInterceptor(tokenStore));
    return dio;
  }
}

class _AuthInterceptor extends Interceptor {
  const _AuthInterceptor(this._tokenStore);

  final SecureTokenStore _tokenStore;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final tokens = await _tokenStore.read();
    if (tokens != null) {
      options.headers[Headers.wwwAuthenticateHeader] =
          'Bearer ${tokens.accessToken}';
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    }

    handler.next(options);
  }
}
