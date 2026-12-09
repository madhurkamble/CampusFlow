import 'package:campus_flow/app.dart';
import 'package:campus_flow/core/constants/app_routes.dart';
import 'package:campus_flow/core/router/app_router.dart';
import 'package:campus_flow/core/utils/form_validators.dart';
import 'package:campus_flow/features/authentication/presentation/role_destination_screen.dart';
import 'package:campus_flow/models/user_role.dart';
import 'package:campus_flow/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

  group('UserRole & AuthSessionNotifier security', () {
    test('public registration only allows student and staff', () {
      expect(UserRole.selfRegistrableRoles, [UserRole.student, UserRole.staff]);
      expect(UserRole.selfRegistrableRoles, isNot(contains(UserRole.admin)));
      expect(
        UserRole.selfRegistrableRoles,
        isNot(contains(UserRole.technician)),
      );
      expect(
        UserRole.selfRegistrableRoles,
        isNot(contains(UserRole.departmentHead)),
      );
    });

    test('registerPreview rejects privileged role elevation', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        () => container
            .read(authSessionProvider.notifier)
            .registerPreview(
              name: 'Test',
              email: 'admin@college.edu',
              role: UserRole.admin,
            ),
        throwsArgumentError,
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

  group('Authentication UI Flows', () {
    testWidgets('LoginScreen validates inputs and routes by role', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: CampusFlowApp()));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to CampusFlow'), findsOneWidget);

      // Submit empty form -> validation errors
      final signInFinder = find.text('Sign In');
      await tester.ensureVisible(signInFinder);
      await tester.tap(signInFinder);
      await tester.pumpAndSettle();
      expect(find.text('Email address is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);

      // Fill valid credentials and sign in as Student
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Campus Email'),
        'student@college.edu',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'campus123',
      );
      await tester.ensureVisible(signInFinder);
      await tester.tap(signInFinder);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Student Portal'), findsOneWidget);
      expect(find.text('Student Workspace'), findsOneWidget);

      // Sign out returns to LoginScreen
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to CampusFlow'), findsOneWidget);
    });

    testWidgets(
      'RegisterScreen restricts role selection to Student/Staff and validates',
      (WidgetTester tester) async {
        await tester.pumpWidget(const ProviderScope(child: CampusFlowApp()));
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

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Full Name'),
          'Riya Sharma',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Campus Email'),
          'riya@college.edu',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Department / Program'),
          'Computer Engineering',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          'secret123',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Confirm Password'),
          'mismatch',
        );

        final submitButton = find.text('Create Student Account');
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(find.text('Passwords do not match'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Confirm Password'),
          'secret123',
        );
        await tester.tap(submitButton);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        expect(find.text('Student Portal'), findsOneWidget);
      },
    );

    testWidgets('ForgotPasswordScreen validates email and confirms request', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: CampusFlowApp()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();

      expect(find.text('Forgot your password?'), findsOneWidget);

      await tester.tap(find.text('Send Reset Instructions'));
      await tester.pumpAndSettle();
      expect(find.text('Email address is required'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Registered Email'),
        'staff@college.edu',
      );
      await tester.tap(find.text('Send Reset Instructions'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Reset Request Prepared'), findsOneWidget);
      expect(find.textContaining('staff@college.edu'), findsAtLeastNWidgets(1));
    });

    testWidgets('RoleDestinationScreen blocks unauthenticated access', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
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
