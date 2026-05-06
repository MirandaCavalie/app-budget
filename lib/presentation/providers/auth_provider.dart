import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/storage/secure_storage.dart';
import '../../core/storage/local_storage.dart';
import '../../data/models/user_model.dart';

enum AuthStatus { initial, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? error;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
    this.isLoading = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? error,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    apiClient: ref.watch(apiClientProvider),
    secureStorage: ref.watch(secureStorageProvider),
    localStorage: ref.watch(localStorageProvider),
  );
});

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient apiClient;
  final SecureStorageService secureStorage;
  final LocalStorageService localStorage;

  AuthNotifier({
    required this.apiClient,
    required this.secureStorage,
    required this.localStorage,
  }) : super(const AuthState());

  Future<void> checkAuthStatus() async {
    final token = await secureStorage.getAccessToken();
    if (token != null) {
      state = state.copyWith(status: AuthStatus.authenticated);
    } else {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> signInWithApple(String identityToken) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await apiClient.post(
        ApiEndpoints.authApple,
        data: {'identity_token': identityToken},
      );
      final data = response.data as Map<String, dynamic>;
      await secureStorage.saveAccessToken(data['access_token']);
      await secureStorage.saveRefreshToken(data['refresh_token']);

      final user = UserModel.fromJson(data['user']);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al iniciar sesion con Apple',
      );
    }
  }

  Future<void> signInWithGoogle(String idToken) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await apiClient.post(
        ApiEndpoints.authGoogle,
        data: {'id_token': idToken},
      );
      final data = response.data as Map<String, dynamic>;
      await secureStorage.saveAccessToken(data['access_token']);
      await secureStorage.saveRefreshToken(data['refresh_token']);

      final user = UserModel.fromJson(data['user']);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al iniciar sesion con Google',
      );
    }
  }

  Future<void> signOut() async {
    await secureStorage.clearAll();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
