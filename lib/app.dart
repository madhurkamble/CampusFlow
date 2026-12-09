import 'package:campus_flow/core/constants/app_constants.dart';
import 'package:campus_flow/core/constants/app_routes.dart';
import 'package:campus_flow/core/router/app_router.dart';
import 'package:campus_flow/core/theme/app_theme.dart';
import 'package:campus_flow/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root Material 3 application widget wired to Riverpod state and routing.
class CampusFlowApp extends ConsumerWidget {
  const CampusFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      initialRoute: AppRoutes.login,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
