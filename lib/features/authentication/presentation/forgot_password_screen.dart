import 'package:campus_flow/core/constants/app_constants.dart';
import 'package:campus_flow/core/utils/form_validators.dart';
import 'package:campus_flow/core/widgets/widgets.dart';
import 'package:campus_flow/features/authentication/presentation/widgets/auth_screen_shell.dart';
import 'package:flutter/material.dart';

/// Password recovery request screen with email validation and feedback state.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isSubmitting = false;
  String? _submittedEmail;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleResetRequest() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      _submittedEmail = _emailController.text.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return AuthScreenShell(
      appBarTitle: 'Reset Password',
      title: 'Forgot your password?',
      subtitle:
          'Enter your registered campus email to request password reset instructions.',
      footer: Center(
        child: AppButton(
          label: 'Back to Sign In',
          variant: AppButtonVariant.text,
          icon: Icons.arrow_back_rounded,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_submittedEmail != null) ...[
              AppInfoBanner(
                title: 'Reset Request Prepared',
                message:
                    'Reset request validated for $_submittedEmail. Live email delivery will be connected via Firebase Auth on Day 4.',
                type: AppBannerType.success,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Text(
              'We will send a password reset link once Firebase Authentication is connected.',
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
              validator: FormValidators.email,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Send Reset Instructions',
              icon: Icons.mark_email_read_outlined,
              fullWidth: true,
              isLoading: _isSubmitting,
              onPressed: _handleResetRequest,
            ),
          ],
        ),
      ),
    );
  }
}
