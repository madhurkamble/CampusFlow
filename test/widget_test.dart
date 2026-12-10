import 'package:campus_flow/app.dart';
import 'package:campus_flow/core/constants/app_constants.dart';
import 'package:campus_flow/core/constants/app_routes.dart';
import 'package:campus_flow/core/widgets/widgets.dart';
import 'package:campus_flow/features/home/presentation/day2_shell_screen.dart';
import 'package:campus_flow/models/user_profile.dart';
import 'package:campus_flow/models/user_role.dart';
import 'package:campus_flow/providers/auth_provider.dart';
import 'package:campus_flow/providers/theme_provider.dart';
import 'package:campus_flow/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoOpAuthRepository implements AuthRepository {
  @override
  Future<UserProfile?> getCurrentUserProfile() async => null;

  @override
  Future<UserProfile> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String phone = '',
    String departmentId = '',
  }) => throw UnimplementedError();

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<UserProfile> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

void main() {
  group('Day 2 Architecture & Design System', () {
    testWidgets('Day2ShellScreen renders architecture overview and tabs', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(_NoOpAuthRepository()),
          ],
          child: const CampusFlowApp(),
        ),
      );
      Navigator.of(
        tester.element(find.byType(Navigator)),
      ).pushNamed(AppRoutes.designSystem);
      await tester.pumpAndSettle();

      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text('CampusFlow Operations Platform'), findsOneWidget);
      expect(find.text('State Management'), findsOneWidget);

      // Navigate to Components tab via NavigationBar/NavigationRail
      await tester.tap(find.text('Components'));
      await tester.pumpAndSettle();

      expect(find.text('Reusable Buttons'), findsOneWidget);
      expect(find.text('Reusable Form Fields'), findsOneWidget);

      // Navigate to Theme tab and switch ThemeMode via Riverpod
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();

      expect(find.text('Material 3 Theme Mode'), findsOneWidget);
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(Day2ShellScreen)),
      );
      expect(container.read(themeModeProvider), ThemeMode.dark);
    });

    testWidgets('AppNavigationShell adapts across compact, medium, expanded', (
      WidgetTester tester,
    ) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      // Compact (<600px) uses NavigationBar
      tester.view.physicalSize = const Size(420, 800);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: Day2ShellScreen())),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // Medium (600-959px) uses collapsed NavigationRail
      tester.view.physicalSize = const Size(760, 800);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      final mediumRail = tester.widget<NavigationRail>(
        find.byType(NavigationRail),
      );
      expect(mediumRail.extended, isFalse);

      // Expanded (>=960px) uses extended NavigationRail
      tester.view.physicalSize = const Size(1200, 800);
      await tester.pumpAndSettle();
      final expandedRail = tester.widget<NavigationRail>(
        find.byType(NavigationRail),
      );
      expect(expandedRail.extended, isTrue);
    });

    testWidgets(
      'AppButton disables tap while loading, AppTextField toggles, AppLoader renders',
      (WidgetTester tester) async {
        var tapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  AppButton(
                    label: 'Submit',
                    isLoading: true,
                    onPressed: () => tapped = true,
                  ),
                  const AppTextField(
                    label: 'Password',
                    obscureText: true,
                    enablePasswordToggle: true,
                  ),
                  const AppLoader(message: 'Loading...'),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Submit'));
        await tester.pump();
        expect(tapped, isFalse);
        expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
        expect(find.text('Loading...'), findsOneWidget);

        expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
        await tester.tap(find.byIcon(Icons.visibility_outlined));
        await tester.pump();
        expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
      },
    );
  });
}
