import 'package:flutter_coffee_shop/data/auth_repository.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/profile/providers/profile_provider.dart';
import 'package:flutter_coffee_shop/models/auth_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  final AuthUser? user;
  final bool loading;
  final String? error;

  const AuthState({this.user, this.loading = false, this.error});

  bool get isSignedIn => user != null;

  AuthState copyWith({
    AuthUser? user,
    bool? loading,
    String? error,
    bool clearUser = false,
    bool clearError = false,
  }) => AuthState(
    user: clearUser ? null : (user ?? this.user),
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
  );
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() =>
      AuthState(user: ref.watch(authRepositoryProvider).currentUser());

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final user = await _repo.signIn(email: email, password: password);
      state = AuthState(user: user);
      _pushToProfile(user);
      return true;
    } on AuthException catch (error) {
      state = state.copyWith(loading: false, error: error.message);
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final user = await _repo.signUp(
        name: name,
        email: email,
        password: password,
      );
      state = AuthState(user: user);
      _pushToProfile(user);
      return true;
    } on AuthException catch (error) {
      state = state.copyWith(loading: false, error: error.message);
      return false;
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(loading: true, clearError: true);
    await _repo.signOut();
    state = const AuthState();
    ref.read(profileProvider.notifier).reset();
  }

  Future<bool> requestPasswordReset(String email) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      await _repo.requestPasswordReset(email);
      state = state.copyWith(loading: false);
      return true;
    } on AuthException catch (error) {
      state = state.copyWith(loading: false, error: error.message);
      return false;
    }
  }

  void clearError() => state = state.copyWith(clearError: true);

  void _pushToProfile(AuthUser user) =>
      ref.read(profileProvider.notifier).update(
        name: user.name.isEmpty ? null : user.name,
        email: user.email,
      );
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// Whether the first-run welcome screen has been dismissed. Kept out of
/// [AuthState] because it outlives any single session.
class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(authRepositoryProvider).hasSeenOnboarding();

  Future<void> markSeen() async {
    if (state) return;
    await ref.read(authRepositoryProvider).setSeenOnboarding();
    state = true;
  }
}

final onboardingSeenProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);
