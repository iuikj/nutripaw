import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_core/mobile_core.dart';

final mobileEnvironmentProvider = Provider<MobileEnvironment>(
  (ref) => throw UnimplementedError('MobileEnvironment must be provided'),
);

final tokenStoreProvider = Provider<SecureTokenStore>(
  (ref) => const SecureTokenStore(),
);

final appPreferencesProvider = FutureProvider<AppPreferences>((ref) {
  return AppPreferences.create();
});

final apiClientProvider = Provider<NutriPawApiClient>((ref) {
  final dio = DioFactory(
    environment: ref.watch(mobileEnvironmentProvider),
    tokenStore: ref.watch(tokenStoreProvider),
  ).create();

  return NutriPawApiClient(NutriPawRestClient(dio), streamingDio: dio);
});
