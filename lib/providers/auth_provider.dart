import 'package:campus_flow/models/user_profile.dart';
import 'package:campus_flow/models/user_role.dart';
import 'package:campus_flow/services/auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the active [AuthRepository] implementation.
/// Overridden in widget tests with a fake repository.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(),
);

/// Authentication session state backed by Firebase Auth and Firestore profiles.
class AuthSessionState {
  const AuthSessionState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.isRestoring = false,
    this.profile,
    this.errorMessage,
  });

  final bool isAuthenticated;
  final bool isLoading;
  final bool isRestoring;
  final UserProfile? profile;
  final String? errorMessage;

  UserRole? get role => profile?.role;
  String? get email => profile?.email;
  String? get displayName => profile?.name;

  AuthSessionState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    bool? isRestoring,
    UserProfile? profile,
    String? errorMessage,
    bool clearProfile = false,
    bool clearError = false,
  }) {
    return AuthSessionState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      isRestoring: isRestoring ?? this.isRestoring,
      profile: clearProfile ? null : (profile ?? this.profile),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages Firebase authentication state and Firestore user profile loading.
class AuthSessionNotifier extends Notifier<AuthSessionState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AuthSessionState build() => const AuthSessionState();

  /// Restores an existing Firebase Auth session and loads its Firestore profile.
  Future<UserProfile?> restoreSession() async {
    if (state.isAuthenticated && state.profile != null) {
      return state.profile;
    }

    state = state.copyWith(isRestoring: true, clearError: true);
    try {
      final profile = await _repository.getCurrentUserProfile();
      if (profile != null) {
        state = AuthSessionState(isAuthenticated: true, profile: profile);
        return profile;
      }
      state = const AuthSessionState();
      return null;
    } on AuthFailure catch (e) {
      state = AuthSessionState(errorMessage: e.message);
      return null;
    } catch (_) {
      state = const AuthSessionState();
      return null;
    }
  }

  /// Signs in via Firebase Auth and resolves the user's role from Firestore.
  Future<UserProfile?> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _repository.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = AuthSessionState(isAuthenticated: true, profile: profile);
      return profile;
    } on AuthFailure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return null;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred during sign-in.',
      );
      return null;
    }
  }

  /// Registers a Student or Staff account and saves its Firestore profile.
  Future<UserProfile?> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String phone = '',
    String departmentId = '',
  }) async {
    if (!UserRole.selfRegistrableRoles.contains(role)) {
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'Public registration is restricted to Student and Staff accounts.',
      );
      return null;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _repository.registerWithEmailAndPassword(
        name: name,
        email: email,
        password: password,
        role: role,
        phone: phone,
        departmentId: departmentId,
      );
      state = AuthSessionState(isAuthenticated: true, profile: profile);
      return profile;
    } on AuthFailure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return null;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred during registration.',
      );
      return null;
    }
  }

  /// Sends a password reset email via Firebase Auth.
  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.sendPasswordResetEmail(email);
      state = state.copyWith(isLoading: false, clearError: true);
      return true;
    } on AuthFailure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to send password reset email right now.',
      );
      return false;
    }
  }

  /// Signs out of Firebase Auth and clears local session state.
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.signOut();
    } finally {
      state = const AuthSessionState();
    }
  }

  /// Clears the current authentication error banner.
  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }
}

/// Provides the current Firebase-backed authentication session state.
final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSessionState>(
      AuthSessionNotifier.new,
    );
