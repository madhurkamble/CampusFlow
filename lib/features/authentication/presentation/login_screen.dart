import 'package:campus_flow/core/constants/app_constants.dart';
import 'package:campus_flow/core/constants/app_routes.dart';
import 'package:campus_flow/core/router/app_router.dart';
import 'package:campus_flow/core/utils/form_validators.dart';
import 'package:campus_flow/core/widgets/widgets.dart';
import 'package:campus_flow/features/authentication/presentation/widgets/auth_screen_shell.dart';
import 'package:campus_flow/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Firebase-backed login screen with Firestore-authoritative role routing.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(_restoreExistingSession);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _restoreExistingSession() async {
    final profile = await ref
        .read(authSessionProvider.notifier)
        .restoreSession();
    if (!mounted || profile == null) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRouter.routeForRole(profile.role),
      (_) => false,
    );
  }

  Future<void> _handleSignIn() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final profile = await ref
        .read(authSessionProvider.notifier)
        .signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );

    if (!mounted || profile == null) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRouter.routeForRole(profile.role),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authSessionProvider);
    final textTheme = Theme.of(context).textTheme;

    if (authState.isRestoring) {
      return const Scaffold(
        body: AppLoader(message: 'Checking existing session...'),
      );
    }

    return AuthScreenShell(
      title: 'Sign in to CampusFlow',
      subtitle: 'Access complaints, tracking, and campus operations.',
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          Text('New student or staff member?', style: textTheme.bodyMedium),
          AppButton(
            label: 'Create Account',
            variant: AppButtonVariant.text,
            onPressed: authState.isLoading
                ? null
                : () {
                    ref.read(authSessionProvider.notifier).clearError();
                    Navigator.of(context).pushNamed(AppRoutes.register);
                  },
          ),
          AppButton(
            label: 'Design System',
            variant: AppButtonVariant.text,
            onPressed: authState.isLoading
                ? null
                : () => Navigator.of(context).pushNamed(AppRoutes.designSystem),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (authState.errorMessage != null) ...[
              AppInfoBanner(
                title: 'Sign-In Failed',
                message: authState.errorMessage!,
                type: AppBannerType.error,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            AppTextField(
              controller: _emailController,
              label: 'Campus Email',
              hintText: 'name@college.edu',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              enabled: !authState.isLoading,
              validator: FormValidators.email,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _passwordController,
              label: 'Password',
              hintText: 'Enter your password',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              enablePasswordToggle: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              enabled: !authState.isLoading,
              validator: FormValidators.password,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton(
                label: 'Forgot Password?',
                variant: AppButtonVariant.text,
                onPressed: authState.isLoading
                    ? null
                    : () {
                        ref.read(authSessionProvider.notifier).clearError();
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.forgotPassword);
                      },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Sign In',
              icon: Icons.login_rounded,
              fullWidth: true,
              isLoading: authState.isLoading,
              onPressed: _handleSignIn,
            ),
          ],
        ),
      ),
    );
  }
}
