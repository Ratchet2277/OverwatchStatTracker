import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import '../../../core/api/api_client.dart';
import '../../../core/storage/token_store.dart';
import '../domain/auth_models.dart';

class AuthRepository {
  AuthRepository({required this.apiClient, required this.tokenStore});

  final ApiClient apiClient;
  final TokenStore tokenStore;

  Future<AuthConfigDto> getConfig() async {
    final response = await apiClient.dio.get<Map<String, dynamic>>(
      'auth/config',
      options: _publicRequestOptions,
    );
    return AuthConfigDto.fromJson(response.data!);
  }

  Future<CurrentUserDto> login(String email, String password) async {
    final tokens = await _requestTokens(
      'auth/login',
      LoginRequest(email: email, password: password).toJson(),
    );
    await tokenStore.save(tokens);
    return getCurrentUser();
  }

  Future<CurrentUserDto> register(String email, String password, String? displayName) async {
    final tokens = await _requestTokens(
      'auth/register',
      RegisterRequest(email: email, password: password, displayName: displayName).toJson(),
    );
    await tokenStore.save(tokens);
    return getCurrentUser();
  }

  Future<CurrentUserDto> getCurrentUser() async {
    final response = await apiClient.dio.get<Map<String, dynamic>>('auth/me');
    return CurrentUserDto.fromJson(response.data!);
  }

  Future<CurrentUserDto> loginWithOidc() async {
    final redirectUri = kIsWeb ? Uri.base.resolve('/auth.html').toString() : 'owtracker://auth';
    final challengeUri = Uri.parse(apiClient.dio.options.baseUrl)
        .resolve('auth/oidc/challenge')
        .replace(queryParameters: {'redirectUri': redirectUri});
    final callback = await FlutterWebAuth2.authenticate(
      url: challengeUri.toString(),
      callbackUrlScheme: 'owtracker',
    );
    final code = Uri.parse(callback).queryParameters['code'];
    if (code == null || code.isEmpty) {
      throw const FormatException('The OIDC callback did not contain an authorization code.');
    }

    final tokens = await _requestTokens('auth/exchange', ExchangeRequest(code: code).toJson());
    await tokenStore.save(tokens);
    return getCurrentUser();
  }

  Future<void> logout() async {
    final refreshToken = await tokenStore.readRefreshToken();
    try {
      if (refreshToken != null) {
        await apiClient.dio.post<void>(
          'auth/logout',
          data: LogoutRequest(refreshToken: refreshToken).toJson(),
          options: _publicRequestOptions,
        );
      }
    } on DioException {
      // Local logout still clears the client credentials if the server is unreachable.
    } finally {
      await tokenStore.clear();
    }
  }

  Future<TokenPairDto> _requestTokens(String path, Map<String, dynamic> data) async {
    final response = await apiClient.dio.post<Map<String, dynamic>>(
      path,
      data: data,
      options: _publicRequestOptions,
    );
    return TokenPairDto.fromJson(response.data!);
  }

  static final _publicRequestOptions = Options(
    extra: const {'skipAuth': true, 'skipAuthRefresh': true},
  );
}