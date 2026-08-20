import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recall_frontend/core/network/api_client.dart';
import 'package:recall_frontend/core/network/websocket_client.dart';
import 'package:recall_frontend/features/auth/infrastructure/auth_repository.dart';

class AuthState {
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error, // Can be null to clear
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    _checkInitialAuth();
    return const AuthState();
  }

  Future<void> _checkInitialAuth() async {
    final token = await apiClient.secureStorage.read(key: 'jwt_token');
    if (token != null) {
      ref.read(webSocketClientProvider).connect(token);
      state = state.copyWith(isAuthenticated: true);
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repository = ref.read(authRepositoryProvider);
      final token = await repository.login(email, password);
      
      // Store token securely
      await apiClient.secureStorage.write(key: 'jwt_token', value: token);
      
      // Connect websocket
      ref.read(webSocketClientProvider).connect(token);
      
      state = state.copyWith(isLoading: false, isAuthenticated: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false, 
        error: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> register(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repository = ref.read(authRepositoryProvider);
      await repository.register(email, password);
      
      // Auto login after registration
      return await login(email, password);
    } catch (e) {
      state = state.copyWith(
        isLoading: false, 
        error: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  Future<void> logout() async {
    ref.read(webSocketClientProvider).disconnect();
    await apiClient.secureStorage.delete(key: 'jwt_token');
    state = const AuthState(isAuthenticated: false);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
