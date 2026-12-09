# Changelog

All notable changes to CampusFlow are documented in this file.

## [Day 3] - 2026-12-09

### Added
- `UserRole` enum (`lib/models/user_role.dart`) with strict `selfRegistrableRoles` (`student`, `staff` only) and `tryParse` helper.
- `FormValidators` (`lib/core/utils/form_validators.dart`) for email, password, confirm password, name, phone, and required fields.
- `AuthSessionNotifier` / `authSessionProvider` (`lib/providers/auth_provider.dart`) for Day 3 auth UI state and role-elevation guard.
- Authentication screens (`LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`, `AuthScreenShell`, and `RoleDestinationScreen`) under `lib/features/authentication/presentation/`.
- Role-aware routing (`AppRouter.routeForRole`, `/login`, `/register`, `/forgot-password`, `/design-system`, and role portal routes).
- Unit and widget tests for validators, role restrictions, and authentication flows in `test/auth_test.dart`.

## [Day 2] - 2026-12-08

### Added
- Core constants, breakpoints, spacing/radii tokens, and route constants (`lib/core/constants/`).
- Material 3 light and dark themes (`AppTheme`, `AppColors`) in `lib/core/theme/`.
- Riverpod 3.x `ProviderScope` root setup and `themeModeProvider` / `navigationIndexProvider` in `lib/providers/`.
- Reusable design system widgets (`AppButton`, `AppTextField`, `AppCard`, `AppInfoBanner`, `AppLoader`, `AppEmptyState`, `AppErrorState`) and adaptive `AppNavigationShell` / `ResponsiveLayout` in `lib/core/widgets/`.
- Centralized `AppRouter` (`lib/core/router/app_router.dart`) and `Day2ShellScreen` (`lib/features/home/presentation/day2_shell_screen.dart`).
- Expanded widget test suite for theme switching, responsive navigation breakpoints, and reusable component behavior.

## [Day 1] - 2026-12-07

### Added
- Initialized `campus_flow` Flutter project (`com.campusflow`).
- Created modular folder structure (`lib/core`, `lib/models`, `lib/services`, `lib/providers`, `lib/features/*`, `firebase/functions`, `assets/images`, `docs`).
- Added `flutter_riverpod` dependency.
- Replaced Flutter default counter screen with CampusFlow Day 1 starter UI and updated widget smoke test.
- Configured `.gitignore` with secret/credential exclusions.
- Added GitHub Actions workflows (`flutter_ci.yml`, `android_build.yml`, `firebase_ci.yml`).
- Added `README.md` and `DEVELOPMENT_PROGRESS.md`.
