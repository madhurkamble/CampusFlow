import 'package:campus_flow/core/constants/app_constants.dart';
import 'package:campus_flow/core/router/app_router.dart';
import 'package:campus_flow/core/utils/form_validators.dart';
import 'package:campus_flow/core/widgets/widgets.dart';
import 'package:campus_flow/features/authentication/presentation/widgets/auth_screen_shell.dart';
import 'package:campus_flow/models/user_role.dart';
import 'package:campus_flow/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Public registration screen restricted strictly to Student and Staff roles.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _departmentController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  UserRole _selectedRole = UserRole.student;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _departmentController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final profile = await ref
        .read(authSessionProvider.notifier)
        .register(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          role: _selectedRole,
          phone: _phoneController.text,
          departmentId: _departmentController.text,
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

    return AuthScreenShell(
      appBarTitle: 'Create Account',
      title: 'Register for CampusFlow',
      subtitle: 'Create a Student or Staff account to submit and track issues.',
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          Text('Already registered?', style: textTheme.bodyMedium),
          AppButton(
            label: 'Back to Sign In',
            variant: AppButtonVariant.text,
            onPressed: authState.isLoading
                ? null
                : () {
                    ref.read(authSessionProvider.notifier).clearError();
                    Navigator.of(context).pop();
                  },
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
                title: 'Registration Failed',
                message: authState.errorMessage!,
                type: AppBannerType.error,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Text('Account Type', style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            SegmentedButton<UserRole>(
              segments: [
                for (final role in UserRole.selfRegistrableRoles)
                  ButtonSegment<UserRole>(
                    value: role,
                    label: Text(role.label),
                    icon: Icon(role.icon),
                  ),
              ],
              selected: {_selectedRole},
              onSelectionChanged: authState.isLoading
                  ? null
                  : (selection) =>
                        setState(() => _selectedRole = selection.first),
            ),
            const SizedBox(height: AppSpacing.sm),
            const AppInfoBanner(
              message:
                  'Public registration is available for Student and Staff accounts only. Technician, Department Head, and Administrator accounts are provisioned by an administrator.',
              type: AppBannerType.info,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _nameController,
              label: 'Full Name',
              hintText: 'Enter your full name',
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              enabled: !authState.isLoading,
              validator: FormValidators.fullName,
            ),
            const SizedBox(height: AppSpacing.md),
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
              controller: _phoneController,
              label: 'Phone Number (Optional)',
              hintText: '10-digit mobile number',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              enabled: !authState.isLoading,
              validator: (value) => FormValidators.phone(value),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _departmentController,
              label: 'Department / Program',
              hintText: 'e.g. Computer Engineering',
              prefixIcon: Icons.business_outlined,
              textInputAction: TextInputAction.next,
              enabled: !authState.isLoading,
              validator: (value) => FormValidators.requiredField(
                value,
                fieldName: 'Department or program',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _passwordController,
              label: 'Password',
              hintText: 'Minimum 6 characters',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              enablePasswordToggle: true,
              textInputAction: TextInputAction.next,
              enabled: !authState.isLoading,
              validator: FormValidators.password,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _confirmPasswordController,
              label: 'Confirm Password',
              hintText: 'Re-enter your password',
              prefixIcon: Icons.lock_reset_outlined,
              obscureText: true,
              enablePasswordToggle: true,
              textInputAction: TextInputAction.done,
              enabled: !authState.isLoading,
              validator: (value) => FormValidators.confirmPassword(
                value,
                _passwordController.text,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Create ${_selectedRole.label} Account',
              icon: Icons.person_add_alt_1_rounded,
              fullWidth: true,
              isLoading: authState.isLoading,
              onPressed: _handleRegister,
            ),
          ],
        ),
      ),
    );
  }
}
