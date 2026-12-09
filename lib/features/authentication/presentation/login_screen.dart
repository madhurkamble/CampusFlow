import 'package:campus_flow/core/constants/app_constants.dart';
import 'package:campus_flow/core/constants/app_routes.dart';
import 'package:campus_flow/core/router/app_router.dart';
import 'package:campus_flow/core/utils/form_validators.dart';
import 'package:campus_flow/core/widgets/widgets.dart';
import 'package:campus_flow/features/authentication/presentation/widgets/auth_screen_shell.dart';
import 'package:campus_flow/models/user_role.dart';
import 'package:campus_flow/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Authentication login screen with form validation and role-aware navigation.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _previewRole = UserRole.student;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    ref
        .read(authSessionProvider.notifier)
        .signInPreview(email: _emailController.text, role: _previewRole);

    setState(() => _isSubmitting = false);
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRouter.routeForRole(_previewRole),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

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
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.register),
          ),
          AppButton(
            label: 'Design System',
            variant: AppButtonVariant.text,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.designSystem),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _emailController,
              label: 'Campus Email',
              hintText: 'name@college.edu',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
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
              validator: FormValidators.password,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton(
                label: 'Forgot Password?',
                variant: AppButtonVariant.text,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.forgotPassword),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<UserRole>(
              initialValue: _previewRole,
              decoration: const InputDecoration(
                labelText: 'Role Routing Preview (Day 3 UI)',
                prefixIcon: Icon(Icons.route_outlined),
              ),
              items: [
                for (final role in UserRole.values)
                  DropdownMenuItem(value: role, child: Text(role.label)),
              ],
              onChanged: _isSubmitting
                  ? null
                  : (role) {
                      if (role != null) {
                        setState(() => _previewRole = role);
                      }
                    },
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Day 3 UI preview: simulates role routing after validation. Day 4 loads roles securely from Firebase.',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Sign In',
              icon: Icons.login_rounded,
              fullWidth: true,
              isLoading: _isSubmitting,
              onPressed: _handleSignIn,
            ),
          ],
        ),
      ),
    );
  }
}
