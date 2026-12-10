import 'package:campus_flow/app.dart';
import 'package:campus_flow/core/constants/app_routes.dart';
import 'package:campus_flow/core/router/app_router.dart';
import 'package:campus_flow/core/utils/form_validators.dart';
import 'package:campus_flow/features/authentication/presentation/role_destination_screen.dart';
import 'package:campus_flow/models/user_profile.dart';
import 'package:campus_flow/models/user_role.dart';
import 'package:campus_flow/providers/auth_provider.dart';
import 'package:campus_flow/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.initialProfile, Map<String, UserProfile>? users})
    : _users = Map<String, UserProfile>.from(users ?? {}),
      _currentProfile = initialProfile;

  final UserProfile? initialProfile;
  final Map<String, UserProfile> _users;
  UserProfile? _currentProfile;
  bool shouldFailPasswordReset = false;

  @override
  Future<UserProfile?> getCurrentUserProfile() async => _currentProfile;

  @override
  Future<UserProfile> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final profile = _users[email.trim().toLowerCase()];
    if (profile == null || password != 'campus123') {
      throw const AuthFailure(
        'Invalid email or password. Please check your credentials.',
        code: 'invalid-credential',
      );
    }
    if (!profile.isActive) {
      throw const AuthFailure(
        'Your account is currently deactivated. Contact an administrator.',
        code: 'account-inactive',
      );
    }
    _currentProfile = profile;
    return profile;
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
    if (!UserRole.selfRegistrableRoles.contains(role)) {
      throw const AuthFailure(
        'Public registration is restricted to Student and Staff accounts.',
        code: 'forbidden-role',
      );
    }
    final normalizedEmail = email.trim().toLowerCase();
    if (_users.containsKey(normalizedEmail)) {
      throw const AuthFailure(
        'An account with this email address already exists.',
        code: 'email-already-in-use',
      );
    }
    final profile = UserProfile(
      uid: 'uid-${_users.length + 1}',
      name: name.trim(),
      email: normalizedEmail,
      role: role,
      phone: phone.trim(),
      departmentId: departmentId.trim(),
      isActive: true,
    );
    _users[normalizedEmail] = profile;
    _currentProfile = profile;
    return profile;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (shouldFailPasswordReset) {
      throw const AuthFailure(
        'Network error. Please check your internet connection.',
        code: 'network-request-failed',
      );
    }
  }

  @override
  Future<void> signOut() async {
    _currentProfile = null;
  }
}

void main() {
  group('FormValidators', () {
    test('validates email addresses accurately', () {
      expect(FormValidators.email(''), isNotNull);
      expect(FormValidators.email('not-an-email'), isNotNull);
      expect(FormValidators.email('student@college.edu'), isNull);
    });

    test('validates password and confirm password', () {
      expect(FormValidators.password('123'), isNotNull);
      expect(FormValidators.password('secret1'), isNull);
      expect(FormValidators.confirmPassword('other', 'secret1'), isNotNull);
      expect(FormValidators.confirmPassword('secret1', 'secret1'), isNull);
    });

    test('validates full name and phone numbers', () {
      expect(FormValidators.fullName('A'), isNotNull);
      expect(FormValidators.fullName('Aarav Mehta'), isNull);
      expect(FormValidators.phone(''), isNull);
      expect(FormValidators.phone('12345'), isNotNull);
      expect(FormValidators.phone('+91 9876543210'), isNull);
    });
  });

  group('UserProfile & AuthSecurity', () {
    test('parses valid Firestore profile map and serializes cleanly', () {
      final now = DateTime(2026, 12, 10, 12, 0);
      final profile = UserProfile.fromMap({
        'uid': 'u1',
        'name': 'Riya Sharma',
        'email': 'riya@college.edu',
        'phone': '9876543210',
        'role': 'department_head',
        'departmentId': 'Computer Engineering',
        'isActive': true,
        'createdAt': Timestamp.fromDate(now),
      }, uid: 'u1');

      expect(profile.uid, 'u1');
      expect(profile.role, UserRole.departmentHead);
      expect(profile.departmentId, 'Computer Engineering');
      expect(profile.createdAt, now);

      final map = profile.toMap();
      expect(map['role'], 'department_head');
      expect(map['isActive'], true);
    });

    test('throws FormatException on invalid or missing role', () {
      expect(
        () => UserProfile.fromMap({
          'email': 'bad@college.edu',
          'role': 'super_root',
        }, uid: 'u2'),
        throwsFormatException,
      );
    });

    test('public registration only allows student and staff', () async {
      final repo = FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      expect(UserRole.selfRegistrableRoles, [UserRole.student, UserRole.staff]);

      final result = await container
          .read(authSessionProvider.notifier)
          .register(
            name: 'Test Admin',
            email: 'admin@college.edu',
            password: 'password123',
            role: UserRole.admin,
          );
      expect(result, isNull);
      expect(
        container.read(authSessionProvider).errorMessage,
        contains('Student and Staff'),
      );
    });

    test('maps FirebaseAuthException codes to readable messages', () {
      expect(
        FirebaseAuthRepository.mapFirebaseAuthError('email-already-in-use'),
        contains('already exists'),
      );
      expect(
        FirebaseAuthRepository.mapFirebaseAuthError('invalid-credential'),
        contains('Invalid email or password'),
      );
    });

    test('AppRouter maps each role to its dedicated route', () {
      expect(AppRouter.routeForRole(UserRole.student), AppRoutes.studentHome);
      expect(AppRouter.routeForRole(UserRole.staff), AppRoutes.staffHome);
      expect(
        AppRouter.routeForRole(UserRole.technician),
        AppRoutes.technicianHome,
      );
      expect(
        AppRouter.routeForRole(UserRole.departmentHead),
        AppRoutes.departmentHeadHome,
      );
      expect(AppRouter.routeForRole(UserRole.admin), AppRoutes.adminHome);
    });
  });

  group('Firebase-Backed Authentication UI Flows', () {
    testWidgets(
      'LoginScreen shows error on invalid credentials and routes by Firestore role',
      (WidgetTester tester) async {
        final repo = FakeAuthRepository(
          users: {
            'tech@college.edu': const UserProfile(
              uid: 'tech-1',
              name: 'Vikram Patel',
              email: 'tech@college.edu',
              role: UserRole.technician,
              departmentId: 'Electrical',
            ),
          },
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [authRepositoryProvider.overrideWithValue(repo)],
            child: const CampusFlowApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sign in to CampusFlow'), findsOneWidget);

        // Invalid password triggers AuthFailure banner
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Campus Email'),
          'tech@college.edu',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          'wrongpass',
        );
        final signInFinder = find.text('Sign In');
        await tester.ensureVisible(signInFinder);
        await tester.tap(signInFinder);
        await tester.pumpAndSettle();

        expect(find.text('Sign-In Failed'), findsOneWidget);

        // Valid credentials resolve technician role from repository
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          'campus123',
        );
        await tester.ensureVisible(signInFinder);
        await tester.tap(signInFinder);
        await tester.pumpAndSettle();

        expect(find.text('Technician Portal'), findsOneWidget);
        expect(find.text('Technician Workspace'), findsOneWidget);
        expect(find.text('Department: Electrical'), findsOneWidget);

        // Sign out returns to LoginScreen
        await tester.tap(find.text('Sign Out'));
        await tester.pumpAndSettle();
        expect(find.text('Sign in to CampusFlow'), findsOneWidget);
      },
    );

    testWidgets('Restores existing authenticated session on startup', (
      WidgetTester tester,
    ) async {
      final repo = FakeAuthRepository(
        initialProfile: const UserProfile(
          uid: 'admin-1',
          name: 'Principal Admin',
          email: 'admin@college.edu',
          role: UserRole.admin,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(repo)],
          child: const CampusFlowApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Administrator Portal'), findsOneWidget);
      expect(find.text('Administrator Workspace'), findsOneWidget);
    });

    testWidgets(
      'RegisterScreen restricts role selection to Student/Staff and persists profile',
      (WidgetTester tester) async {
        final repo = FakeAuthRepository();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [authRepositoryProvider.overrideWithValue(repo)],
            child: const CampusFlowApp(),
          ),
        );
        await tester.pumpAndSettle();

        final createAccountLink = find.text('Create Account');
        await tester.ensureVisible(createAccountLink);
        await tester.tap(createAccountLink);
        await tester.pumpAndSettle();

        expect(find.text('Register for CampusFlow'), findsOneWidget);
        expect(find.text('Student'), findsOneWidget);
        expect(find.text('Staff'), findsOneWidget);
        expect(find.text('Administrator'), findsNothing);
        expect(find.text('Technician'), findsNothing);
        expect(find.text('Department Head'), findsNothing);

        await tester.tap(find.text('Staff'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Full Name'),
          'Meera Nair',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Campus Email'),
          'meera@college.edu',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Department / Program'),
          'Library',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          'secret123',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Confirm Password'),
          'secret123',
        );

        final submitButton = find.text('Create Staff Account');
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(find.text('Staff Portal'), findsOneWidget);
        expect(find.text('Department: Library'), findsOneWidget);
      },
    );

    testWidgets('ForgotPasswordScreen calls repository and confirms email', (
      WidgetTester tester,
    ) async {
      final repo = FakeAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(repo)],
          child: const CampusFlowApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Registered Email'),
        'staff@college.edu',
      );
      await tester.tap(find.text('Send Reset Instructions'));
      await tester.pumpAndSettle();

      expect(find.text('Reset Email Sent'), findsOneWidget);
      expect(find.textContaining('staff@college.edu'), findsAtLeastNWidgets(1));
    });

    testWidgets('RoleDestinationScreen blocks unauthenticated access', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          ],
          child: const MaterialApp(
            home: RoleDestinationScreen(expectedRole: UserRole.admin),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Access Restricted'), findsOneWidget);
      expect(find.text('Go to Sign In'), findsOneWidget);
    });
  });
}
