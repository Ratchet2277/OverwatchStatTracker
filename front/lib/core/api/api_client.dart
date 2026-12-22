import 'package:dio/dio.dart';

import '../../features/auth/domain/auth_models.dart';
import '../config/app_config.dart';
import '../storage/token_store.dart';

class ApiClient {
  ApiClient({required AppConfig config, required this.tokenStore})
      : dio = Dio(_baseOptions(config.apiBaseUrl)),
        _refreshDio = Dio(_baseOptions(config.apiBaseUrl)) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['skipAuth'] != true) {
            final accessToken = await tokenStore.readAccessToken();
            if (accessToken != null) {
              options.headers['Authorization'] = 'Bearer $accessToken';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final request = error.requestOptions;
          if (error.response?.statusCode != 401 ||
              request.extra['skipAuthRefresh'] == true ||
              request.extra['_retried'] == true) {
            handler.next(error);
            return;
          }

          final tokens = await _refreshTokens();
          if (tokens == null) {
            handler.next(error);
            return;
          }

          request
            ..extra['_retried'] = true
            ..headers['Authorization'] = 'Bearer ${tokens.accessToken}';
          try {
            handler.resolve(await dio.fetch<dynamic>(request));
          } on DioException catch (retryError) {
            handler.next(retryError);
          }
        },
      ),
    );
  }

  final TokenStore tokenStore;
  final Dio dio;
  final Dio _refreshDio;
  Future<TokenPairDto?>? _refreshInProgress;

  Future<TokenPairDto?> _refreshTokens() {
    final activeRefresh = _refreshInProgress;
    if (activeRefresh != null) {
      return activeRefresh;
    }

    final refresh = _performRefresh();
    _refreshInProgress = refresh;
    return refresh.whenComplete(() => _refreshInProgress = null);
  }

  Future<TokenPairDto?> _performRefresh() async {
    final refreshToken = await tokenStore.readRefreshToken();
    if (refreshToken == null) {
      return null;
    }

    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        'auth/refresh',
        data: RefreshRequest(refreshToken: refreshToken).toJson(),
      );
      final tokens = TokenPairDto.fromJson(response.data!);
      await tokenStore.save(tokens);
      return tokens;
    } on DioException {
      await tokenStore.clear();
      return null;
    }
  }

  void close() {
    dio.close(force: true);
    _refreshDio.close(force: true);
  }

  static BaseOptions _baseOptions(String baseUrl) => BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {'Accept': 'application/json'},
      );
}