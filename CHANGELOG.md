# Changelog

All notable changes to CampusFlow are documented in this file.

## [Day 4] - 2026-12-10

### Added
- Connected Firebase project `campusflow-app-b2099` via FlutterFire (`lib/firebase_options.dart`, `firebase.json`) and added `firebase_core`, `firebase_auth`, and `cloud_firestore`.
- `UserProfile` model (`lib/models/user_profile.dart`) for `users/{uid}` Firestore documents.
- `AuthRepository` and `FirebaseAuthRepository` (`lib/services/auth_service.dart`) handling Firebase Auth login, Student/Staff-restricted registration, Firestore profile creation, password reset, logout, and error mapping.
- `firebase/firestore.rules` and `firebase/firestore.indexes.json` deployed to `campusflow-app-b2099`, preventing self-elevation of `role`, `uid`, `email`, or `isActive`.
- Mocked `FakeAuthRepository` unit and widget tests in `test/auth_test.dart`.

### Changed
- Initialized Firebase in `lib/main.dart` and connected `authSessionProvider`, `LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`, and `RoleDestinationScreen` to real Firebase Auth and Firestore-authoritative roles.
- Configured `android/app/build.gradle.kts` to apply `com.google.gms.google-services` conditionally when `google-services.json` is present.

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
