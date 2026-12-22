import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/auth_models.dart';

class AuthState {
  const AuthState({
    this.isLoading = false,
    this.config,
    this.user,
    this.error,
  });

  final bool isLoading;
  final AuthConfigDto? config;
  final CurrentUserDto? user;
  final String? error;

  bool get isAuthenticated => user != null;
  bool get isAdmin => user?.isAdmin ?? false;
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState(isLoading: true);

  Future<void> initialize() async {
    try {
      final repository = ref.read(authRepositoryProvider);
      final config = await repository.getConfig();
      final accessToken = await ref.read(tokenStoreProvider).readAccessToken();
      if (accessToken == null) {
        state = AuthState(config: config);
        return;
      }

      try {
        final user = await repository.getCurrentUser();
        state = AuthState(config: config, user: user);
      } on DioException {
        await ref.read(tokenStoreProvider).clear();
        state = AuthState(config: config);
      }
    } catch (error) {
      state = AuthState(error: _errorMessage(error));
    }
  }

  Future<void> login(String email, String password) => _authenticate(
        () => ref.read(authRepositoryProvider).login(email, password),
      );

  Future<void> register(String email, String password, String? displayName) => _authenticate(
        () => ref.read(authRepositoryProvider).register(email, password, displayName),
      );

  Future<void> loginWithOidc() => _authenticate(
        () => ref.read(authRepositoryProvider).loginWithOidc(),
      );

  Future<void> logout() async {
    state = AuthState(isLoading: true, config: state.config);
    await ref.read(authRepositoryProvider).logout();
    state = AuthState(config: state.config);
  }

  void clearError() {
    state = AuthState(isLoading: state.isLoading, config: state.config, user: state.user);
  }

  Future<void> _authenticate(Future<CurrentUserDto> Function() action) async {
    final config = state.config;
    state = AuthState(isLoading: true, config: config);
    try {
      final user = await action();
      state = AuthState(config: config, user: user);
    } catch (error) {
      await ref.read(tokenStoreProvider).clear();
      state = AuthState(config: config, error: _errorMessage(error));
    }
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['detail'] is String) {
        return data['detail'] as String;
      }
      if (error.response?.statusCode == 401) {
        return 'The email or password is incorrect.';
      }
      return error.message ?? 'The request could not be completed.';
    }

    return error.toString();
  }
}

final authProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);