import 'package:campus_flow/core/constants/app_routes.dart';
import 'package:campus_flow/core/widgets/widgets.dart';
import 'package:campus_flow/features/home/presentation/day2_shell_screen.dart';
import 'package:flutter/material.dart';

/// Centralized route generator for CampusFlow.
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const Day2ShellScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Page Not Found')),
            body: AppErrorState(
              title: 'Route Not Found',
              message: 'No screen is configured for "${settings.name}".',
              retryLabel: 'Go Home',
              onRetry: () => Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false),
            ),
          ),
        );
    }
  }
}
