import 'package:campus_flow/models/user_role.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Authentication session state used for role-aware navigation.
/// Day 4 will connect this state to Firebase Authentication and Firestore.
class AuthSessionState {
  const AuthSessionState({
    this.isAuthenticated = false,
    this.role,
    this.email,
    this.displayName,
    this.isLoading = false,
  });

  final bool isAuthenticated;
  final UserRole? role;
  final String? email;
  final String? displayName;
  final bool isLoading;

  AuthSessionState copyWith({
    bool? isAuthenticated,
    UserRole? role,
    String? email,
    String? displayName,
    bool? isLoading,
  }) {
    return AuthSessionState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      role: role ?? this.role,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Manages authentication UI session state prior to Firebase wiring (Day 4).
class AuthSessionNotifier extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() => const AuthSessionState();

  /// Updates session state for Day 3 role-aware login navigation preview.
  void signInPreview({required String email, required UserRole role}) {
    state = AuthSessionState(
      isAuthenticated: true,
      role: role,
      email: email.trim(),
      displayName: role.label,
    );
  }

  /// Updates session state for public registration, rejecting privileged roles.
  void registerPreview({
    required String name,
    required String email,
    required UserRole role,
  }) {
    if (!UserRole.selfRegistrableRoles.contains(role)) {
      throw ArgumentError(
        'Public registration only permits Student or Staff accounts.',
      );
    }

    state = AuthSessionState(
      isAuthenticated: true,
      role: role,
      email: email.trim(),
      displayName: name.trim(),
    );
  }

  /// Clears the active session and returns to unauthenticated state.
  void signOut() {
    state = const AuthSessionState();
  }
}

/// Provides the current authentication session state.
final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSessionState>(
      AuthSessionNotifier.new,
    );
