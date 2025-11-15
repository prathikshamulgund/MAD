import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book_club_app/models/user_profile.dart';
import 'package:book_club_app/services/auth_service.dart';

/// Provides access to AuthService
final authServiceProvider = Provider((ref) => AuthService());

/// Watches Supabase authentication state (login, logout, refresh)
final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

/// CORRECT — listens to auth session changes
final currentUserProvider = StreamProvider<User?>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange.map(
    (event) => event.session?.user,
  );
});

/// Fetch user profile
final userProfileProvider =
    FutureProvider.family<UserProfile?, String>((ref, userId) async {
  if (userId.isEmpty) return null;
  return await ref.watch(authServiceProvider).getUserProfile(userId);
});

/// Handles signup/login/logout
class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AsyncValue.data(null)) {
    _init();
  }

  void _init() {
    final user = _authService.currentUser;
    state = AsyncValue.data(user);
  }

  /// Signup user
  Future<String?> signUp({
    required String email,
    required String password,
    required String username,
    String? fullName,
  }) async {
    try {
      state = const AsyncValue.loading();
      final response = await _authService.signUp(
        email: email,
        password: password,
        username: username,
        fullName: fullName,
      );
      state = AsyncValue.data(response.user);
      return null;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return e.toString();
    }
  }

  /// Sign in user
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      state = const AsyncValue.loading();
      final response = await _authService.signIn(
        email: email,
        password: password,
      );
      state = AsyncValue.data(response.user);
      return null;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return e.toString();
    }
  }

  /// CORRECT LOGOUT FIX
  Future<void> signOut() async {
    await _authService.signOut();

    // Clear state so UI updates
    state = const AsyncValue.data(null);
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});
