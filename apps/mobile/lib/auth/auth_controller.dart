import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_core/mobile_core.dart';

import '../app_providers.dart';

enum AuthView { login, register, reset }

enum PlanShellStatus { idle, generating, completed }

final planShellStatusProvider = StateProvider<PlanShellStatus>((ref) {
  return PlanShellStatus.idle;
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    return AuthController(ref.watch(tokenStoreProvider));
  },
);

class AuthState {
  const AuthState({
    this.isLoading = true,
    this.isAuthenticated = false,
    this.drawerOpen = false,
    this.submitting = false,
    this.view = AuthView.login,
    this.target = '/',
    this.contextLabel = 'Continue with NutriPaw',
    this.resetSignal = 0,
    this.userLabel,
    this.mockMode = true,
  });

  final bool isLoading;
  final bool isAuthenticated;
  final bool drawerOpen;
  final bool submitting;
  final AuthView view;
  final String target;
  final String contextLabel;
  final int resetSignal;
  final String? userLabel;
  final bool mockMode;

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    bool? drawerOpen,
    bool? submitting,
    AuthView? view,
    String? target,
    String? contextLabel,
    int? resetSignal,
    String? userLabel,
    bool? mockMode,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      drawerOpen: drawerOpen ?? this.drawerOpen,
      submitting: submitting ?? this.submitting,
      view: view ?? this.view,
      target: target ?? this.target,
      contextLabel: contextLabel ?? this.contextLabel,
      resetSignal: resetSignal ?? this.resetSignal,
      userLabel: userLabel ?? this.userLabel,
      mockMode: mockMode ?? this.mockMode,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._tokenStore) : super(const AuthState()) {
    _load();
  }

  final SecureTokenStore _tokenStore;

  Future<void> _load() async {
    AuthTokens? tokens;
    try {
      tokens = await _tokenStore.read();
    } catch (_) {
      tokens = null;
    }
    state = state.copyWith(
      isLoading: false,
      isAuthenticated: tokens != null,
      userLabel: tokens == null ? null : 'Saved session',
    );
  }

  void promptAuth({required String target, required String contextLabel}) {
    if (state.isAuthenticated) {
      return;
    }
    state = state.copyWith(
      drawerOpen: true,
      view: AuthView.login,
      target: target,
      contextLabel: contextLabel,
    );
  }

  void closeAuth({bool reset = true}) {
    if (state.submitting) {
      return;
    }
    state = state.copyWith(
      drawerOpen: false,
      view: AuthView.login,
      resetSignal: reset ? state.resetSignal + 1 : state.resetSignal,
    );
  }

  void switchView(AuthView view) {
    if (state.submitting) {
      return;
    }
    state = state.copyWith(view: view);
  }

  void handleAuthBack() {
    if (state.submitting) {
      return;
    }
    if (state.view != AuthView.login) {
      state = state.copyWith(view: AuthView.login);
      return;
    }
    closeAuth();
  }

  void setMockMode(bool value) {
    state = state.copyWith(mockMode: value);
  }

  Future<bool> login({
    required String identity,
    required String password,
  }) async {
    return _completeAuth(identity: identity, password: password);
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
    String code = '',
  }) async {
    return _completeAuth(
      identity: email,
      password: password,
      username: username,
    );
  }

  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    state = state.copyWith(submitting: true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    state = state.copyWith(submitting: false);
    return true;
  }

  Future<void> logout() async {
    try {
      await _tokenStore.clear();
    } catch (_) {
      // Widget tests and early platform bootstrap can run without storage channels.
    }
    state = state.copyWith(
      isAuthenticated: false,
      userLabel: null,
      target: '/',
    );
  }

  Future<bool> _completeAuth({
    required String identity,
    required String password,
    String? username,
  }) async {
    state = state.copyWith(submitting: true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!state.mockMode) {
      try {
        await _tokenStore.write(
          AuthTokens(
            accessToken: 'mock-access-${DateTime.now().millisecondsSinceEpoch}',
            refreshToken:
                'mock-refresh-${DateTime.now().millisecondsSinceEpoch}',
          ),
        );
      } catch (_) {
        // Keep auth usable when secure storage is unavailable.
      }
    }
    state = state.copyWith(
      isAuthenticated: true,
      submitting: false,
      view: AuthView.login,
      userLabel: username?.isNotEmpty == true ? username : identity,
    );
    return true;
  }
}
