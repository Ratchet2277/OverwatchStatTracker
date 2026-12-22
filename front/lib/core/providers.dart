import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api/api_client.dart';
import 'config/app_config.dart';
import 'storage/token_store.dart';
import '../features/auth/data/auth_repository.dart';

final appConfigProvider = Provider<AppConfig>((ref) => throw UnimplementedError('AppConfig must be overridden.'));

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(
    config: ref.watch(appConfigProvider),
    tokenStore: ref.watch(tokenStoreProvider),
  );
  ref.onDispose(client.close);
  return client;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(
      apiClient: ref.watch(apiClientProvider),
      tokenStore: ref.watch(tokenStoreProvider),
    ));