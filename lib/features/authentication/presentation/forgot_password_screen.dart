import 'package:campus_flow/core/constants/app_constants.dart';
import 'package:campus_flow/core/utils/form_validators.dart';
import 'package:campus_flow/core/widgets/widgets.dart';
import 'package:campus_flow/features/authentication/presentation/widgets/auth_screen_shell.dart';
import 'package:campus_flow/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Firebase password reset screen with email validation and error handling.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  String? _submittedEmail;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleResetRequest() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final targetEmail = _emailController.text.trim();
    final sent = await ref
        .read(authSessionProvider.notifier)
        .sendPasswordReset(targetEmail);

    if (!mounted || !sent) return;
    setState(() => _submittedEmail = targetEmail);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authSessionProvider);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return AuthScreenShell(
      appBarTitle: 'Reset Password',
      title: 'Forgot your password?',
      subtitle:
          'Enter your registered campus email to receive a password reset link.',
      footer: Center(
        child: AppButton(
          label: 'Back to Sign In',
          variant: AppButtonVariant.text,
          icon: Icons.arrow_back_rounded,
          onPressed: authState.isLoading
              ? null
              : () {
                  ref.read(authSessionProvider.notifier).clearError();
                  Navigator.of(context).pop();
                },
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (authState.errorMessage != null) ...[
              AppInfoBanner(
                title: 'Reset Failed',
                message: authState.errorMessage!,
                type: AppBannerType.error,
              ),
              const SizedBox(height: AppSpacing.md),
            ] else if (_submittedEmail != null) ...[
              AppInfoBanner(
                title: 'Reset Email Sent',
                message:
                    'If an account exists for $_submittedEmail, a password reset link has been sent to your inbox.',
                type: AppBannerType.success,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Text(
              'Enter the email address associated with your CampusFlow account.',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _emailController,
              label: 'Registered Email',
              hintText: 'name@college.edu',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              enabled: !authState.isLoading,
              validator: FormValidators.email,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Send Reset Instructions',
              icon: Icons.mark_email_read_outlined,
              fullWidth: true,
              isLoading: authState.isLoading,
              onPressed: _handleResetRequest,
            ),
          ],
        ),
      ),
    );
  }
}
