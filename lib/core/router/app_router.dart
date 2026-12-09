import 'package:campus_flow/core/constants/app_routes.dart';
import 'package:campus_flow/core/widgets/widgets.dart';
import 'package:campus_flow/features/authentication/presentation/forgot_password_screen.dart';
import 'package:campus_flow/features/authentication/presentation/login_screen.dart';
import 'package:campus_flow/features/authentication/presentation/register_screen.dart';
import 'package:campus_flow/features/authentication/presentation/role_destination_screen.dart';
import 'package:campus_flow/features/home/presentation/day2_shell_screen.dart';
import 'package:campus_flow/models/user_role.dart';
import 'package:flutter/material.dart';

/// Centralized route generator and role-aware route resolver for CampusFlow.
class AppRouter {
  AppRouter._();

  /// Returns the home route associated with a verified [UserRole].
  static String routeForRole(UserRole role) => role.homeRoute;

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
      case AppRoutes.login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case AppRoutes.register:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ForgotPasswordScreen(),
        );
      case AppRoutes.designSystem:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const Day2ShellScreen(),
        );
      case AppRoutes.studentHome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              const RoleDestinationScreen(expectedRole: UserRole.student),
        );
      case AppRoutes.staffHome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              const RoleDestinationScreen(expectedRole: UserRole.staff),
        );
      case AppRoutes.technicianHome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              const RoleDestinationScreen(expectedRole: UserRole.technician),
        );
      case AppRoutes.departmentHeadHome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RoleDestinationScreen(
            expectedRole: UserRole.departmentHead,
          ),
        );
      case AppRoutes.adminHome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              const RoleDestinationScreen(expectedRole: UserRole.admin),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Page Not Found')),
            body: AppErrorState(
              title: 'Route Not Found',
              message: 'No screen is configured for "${settings.name}".',
              retryLabel: 'Go to Sign In',
              onRetry: () => Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false),
            ),
          ),
        );
    }
  }
}
