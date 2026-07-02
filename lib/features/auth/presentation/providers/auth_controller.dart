import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/sign_up.dart';
import 'auth_providers.dart';
import 'auth_state.dart';

/// Orchestrates auth use cases and exposes [AuthState] to the UI + router.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Resolve any cached session on startup.
    _restoreSession();
    return const AuthState();
  }

  Future<void> _restoreSession() async {
    final result = await ref.read(getCurrentUserProvider).call(const NoParams());
    state = result.when(
      success: (user) => user == null
          ? state.copyWith(status: AuthStatus.unauthenticated)
          : state.copyWith(status: AuthStatus.authenticated, user: user),
      failure: (_) => state.copyWith(status: AuthStatus.unauthenticated),
    );
  }

  Future<void> signIn({required String email, required String password}) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    final result = await ref
        .read(signInProvider)
        .call(SignInParams(email: email.trim(), password: password));
    state = result.when(
      success: (user) => state.copyWith(
        isSubmitting: false,
        status: AuthStatus.authenticated,
        user: user,
      ),
      failure: (f) =>
          state.copyWith(isSubmitting: false, errorMessage: f.message),
    );
  }

  Future<void> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    final result = await ref.read(signUpProvider).call(
          SignUpParams(
            username: username.trim(),
            email: email.trim(),
            password: password,
          ),
        );
    state = result.when(
      success: (user) => state.copyWith(
        isSubmitting: false,
        status: AuthStatus.authenticated,
        user: user,
      ),
      failure: (f) =>
          state.copyWith(isSubmitting: false, errorMessage: f.message),
    );
  }

  Future<void> signOut() async {
    await ref.read(signOutProvider).call(const NoParams());
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() => state = state.copyWith(clearError: true);
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
