import 'package:campus_flow/core/constants/app_constants.dart';
import 'package:campus_flow/core/constants/app_routes.dart';
import 'package:campus_flow/core/widgets/widgets.dart';
import 'package:campus_flow/models/user_role.dart';
import 'package:campus_flow/providers/auth_provider.dart';
import 'package:campus_flow/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Role-aware destination screen confirming Firebase auth & Firestore role guard
/// before full role dashboards are implemented on Day 5.
class RoleDestinationScreen extends ConsumerWidget {
  const RoleDestinationScreen({super.key, required this.expectedRole});

  final UserRole expectedRole;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final profile = session.profile;
    final brightness = Theme.of(context).brightness;
    final isAuthorized =
        session.isAuthenticated &&
        profile != null &&
        profile.role == expectedRole;

    return Scaffold(
      appBar: AppBar(
        title: Text('${expectedRole.label} Portal'),
        actions: [
          IconButton(
            tooltip: brightness == Brightness.dark
                ? 'Switch to light theme'
                : 'Switch to dark theme',
            icon: Icon(
              brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () => ref
                .read(themeModeProvider.notifier)
                .toggleLightDark(brightness),
          ),
          if (isAuthorized)
            IconButton(
              tooltip: 'Sign Out',
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => _signOut(context, ref),
            ),
        ],
      ),
      body: SafeArea(
        child: !isAuthorized
            ? AppErrorState(
                title: 'Access Restricted',
                message:
                    'Please sign in with a ${expectedRole.label} account to access this route.',
                retryLabel: 'Go to Sign In',
                onRetry: () => Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false),
              )
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppCard(
                          title: '${expectedRole.label} Workspace',
                          subtitle: profile.name.isNotEmpty
                              ? '${profile.name} (${profile.email})'
                              : profile.email,
                          trailing: Icon(expectedRole.icon, size: 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(expectedRole.description),
                              if (profile.departmentId.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xs),
                                Text('Department: ${profile.departmentId}'),
                              ],
                              const SizedBox(height: AppSpacing.md),
                              const AppInfoBanner(
                                title: 'Firebase Auth & Profile Active',
                                message:
                                    'Authenticated via Firebase Auth with your role verified from Cloud Firestore. Full role dashboards arrive on Day 5.',
                                type: AppBannerType.success,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: [
                                  AppButton(
                                    label: 'Sign Out',
                                    icon: Icons.logout_rounded,
                                    variant: AppButtonVariant.outlined,
                                    isLoading: session.isLoading,
                                    onPressed: () => _signOut(context, ref),
                                  ),
                                  AppButton(
                                    label: 'Design System',
                                    icon: Icons.palette_outlined,
                                    variant: AppButtonVariant.secondary,
                                    onPressed: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.designSystem),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    await ref.read(authSessionProvider.notifier).signOut();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }
}
