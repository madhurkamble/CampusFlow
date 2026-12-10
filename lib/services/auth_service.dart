import 'package:campus_flow/models/user_profile.dart';
import 'package:campus_flow/models/user_role.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// User-facing exception thrown for authentication and authorization errors.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Contract for authentication and Firestore user profile persistence.
abstract class AuthRepository {
  /// Returns the signed-in user's Firestore profile, or `null` if signed out.
  Future<UserProfile?> getCurrentUserProfile();

  /// Signs in with email and password and loads the authoritative profile/role
  /// from Firestore `users/{uid}`.
  Future<UserProfile> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Registers a new Student or Staff account in Firebase Auth and stores their
  /// profile in Firestore `users/{uid}`.
  Future<UserProfile> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String phone = '',
    String departmentId = '',
  });

  /// Sends a Firebase password reset email to [email].
  Future<void> sendPasswordResetEmail(String email);

  /// Signs out the currently authenticated user.
  Future<void> signOut();
}

/// Production [AuthRepository] backed by Firebase Authentication and Cloud Firestore.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  @override
  Future<UserProfile?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _fetchActiveProfile(user.uid);
  }

  @override
  Future<UserProfile> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Unable to retrieve signed-in user details.');
      }
      return await _fetchActiveProfile(user.uid);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(mapFirebaseAuthError(e.code), code: e.code);
    } on FirebaseException catch (e) {
      throw AuthFailure(
        e.message ?? 'Failed to load user profile from Firestore.',
        code: e.code,
      );
    }
  }

  @override
  Future<UserProfile> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String phone = '',
    String departmentId = '',
  }) async {
    // Enforce public registration restriction before creating an Auth account.
    if (!UserRole.selfRegistrableRoles.contains(role)) {
      throw const AuthFailure(
        'Public registration is restricted to Student and Staff accounts.',
        code: 'forbidden-role',
      );
    }

    User? createdUser;
    try {
      final trimmedName = name.trim();
      final trimmedEmail = email.trim();
      final credential = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      createdUser = credential.user;
      if (createdUser == null) {
        throw const AuthFailure('Account creation returned no user.');
      }

      await createdUser.updateDisplayName(trimmedName);

      final profileData = <String, dynamic>{
        'uid': createdUser.uid,
        'name': trimmedName,
        'email': trimmedEmail,
        'phone': phone.trim(),
        'role': role.key,
        'departmentId': departmentId.trim(),
        'profileImage': '',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _usersCollection.doc(createdUser.uid).set(profileData);

      final now = DateTime.now();
      return UserProfile(
        uid: createdUser.uid,
        name: trimmedName,
        email: trimmedEmail,
        role: role,
        phone: phone.trim(),
        departmentId: departmentId.trim(),
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(mapFirebaseAuthError(e.code), code: e.code);
    } on FirebaseException catch (e) {
      // Avoid leaving an orphaned Auth user without a Firestore profile.
      if (createdUser != null) {
        try {
          await createdUser.delete();
        } catch (_) {}
      }
      throw AuthFailure(
        e.message ?? 'Failed to save user profile to Firestore.',
        code: e.code,
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(mapFirebaseAuthError(e.code), code: e.code);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  Future<UserProfile> _fetchActiveProfile(String uid) async {
    final snapshot = await _usersCollection.doc(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      await _auth.signOut();
      throw const AuthFailure(
        'Your user profile was not found. Please contact an administrator.',
        code: 'profile-not-found',
      );
    }

    final UserProfile profile;
    try {
      profile = UserProfile.fromMap(data, uid: uid);
    } on FormatException catch (e) {
      await _auth.signOut();
      throw AuthFailure(e.message, code: 'invalid-role');
    }

    if (!profile.isActive) {
      await _auth.signOut();
      throw const AuthFailure(
        'Your account is currently deactivated. Contact an administrator.',
        code: 'account-inactive',
      );
    }

    return profile;
  }

  /// Maps Firebase Auth error codes to clear, beginner-friendly messages.
  static String mapFirebaseAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'The email address format is invalid.';
      case 'user-disabled':
        return 'This account has been disabled by an administrator.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password. Please check your credentials.';
      case 'email-already-in-use':
        return 'An account with this email address already exists.';
      case 'weak-password':
        return 'Please choose a stronger password (at least 6 characters).';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase Authentication.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Authentication failed ($code). Please try again.';
    }
  }
}
