import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../data/auth_models.dart';
import '../data/auth_remote_repository.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unauthenticated, authenticating, authenticated, failure }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.tokens,
    this.errorMessage,
  });

  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);

  final AuthStatus status;
  final AuthUser? user;
  final AuthTokens? tokens;
  final String? errorMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null && tokens != null;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    AuthTokens? tokens,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      tokens: tokens ?? this.tokens,
      errorMessage: errorMessage,
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRemoteRepository(apiClient: apiClient);
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthController(repository);
});

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository) : super(const AuthState.unauthenticated());

  final AuthRepository _repository;

  Future<void> login({required String username, required String password}) async {
    state = state.copyWith(status: AuthStatus.authenticating, errorMessage: null);
    try {
      final session = await _repository.login(username: username, password: password);
      state = AuthState(
        status: AuthStatus.authenticated,
        user: session.user,
        tokens: session.tokens,
      );
    } catch (error) {
      state = state.copyWith(status: AuthStatus.failure, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<void> logout() async {
    final tokens = state.tokens;
    if (tokens != null) {
      try {
        await _repository.logout(accessToken: tokens.accessToken);
      } finally {
        state = const AuthState.unauthenticated();
      }
    } else {
      state = const AuthState.unauthenticated();
    }
  }
}
