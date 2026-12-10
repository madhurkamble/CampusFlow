# CampusFlow – Development Progress

## Day 1 – Environment and Project Setup

- **Status:** Completed (local setup, tests, Android debug build, and Git initialization ready for GitHub push)
- **Completed Tasks:**
  - Inspected Flutter (`3.38.7`), Dart (`3.10.7`), Android SDK (`36.1.0`), Git (`2.51.0`), and GitHub CLI (`gh` not installed).
  - Initialized Flutter project (`campus_flow`, org `com.campusflow`).
  - Created initial modular directory layout under `lib/`, `firebase/`, `assets/`, and `docs/`.
  - Added `flutter_riverpod` (`3.3.2`) dependency in `pubspec.yaml`.
  - Configured `.gitignore` to exclude `.env`, secret keys, Firebase service account files, and Android signing credentials.
  - Added initial GitHub Actions workflows (`flutter_ci.yml`, `android_build.yml`, `firebase_ci.yml`).
  - Replaced default counter template in `lib/main.dart` with CampusFlow Material 3 Day 1 starter screen and updated `test/widget_test.dart`.
  - Updated `README.md`, `DEVELOPMENT_PROGRESS.md`, and `CHANGELOG.md`.
  - Connected Git repository (`develop` branch) to `https://github.com/madhurkamble/CampusFlow.git`.
- **Files Added / Modified:**
  - `pubspec.yaml`, `pubspec.lock`, `.gitignore`, `lib/main.dart`, `test/widget_test.dart`
  - `.github/workflows/flutter_ci.yml`, `.github/workflows/android_build.yml`, `.github/workflows/firebase_ci.yml`
  - `README.md`, `DEVELOPMENT_PROGRESS.md`, `CHANGELOG.md`
  - Directory `.gitkeep` placeholders under `lib/`, `firebase/functions/`, `assets/images/`, `docs/`
- **Tests Performed:**
  - `dart format --output=none --set-exit-if-changed .` → Passed (`0` files changed)
  - `flutter analyze` → Passed (`No issues found!`)
  - `flutter test` → Passed (`1/1` widget smoke test passed)
  - `flutter build apk --debug` → Passed (`build\app\outputs\flutter-apk\app-debug.apk` built in 98.9s)
- **Remaining Tasks / Known Issues:**
  - GitHub CLI (`gh`) is not installed locally (optional for CLI workflow monitoring; `git` handles repository sync).
- **Next Day:**
  - Day 2 – Application Architecture and Design System (folder architecture, Riverpod `ProviderScope`, Material 3 theme, reusable widgets, navigation structure, responsive verification).

## Day 2 – Application Architecture and Design System

- **Status:** Completed
- **Completed Tasks:**
  - Established modular core architecture (`lib/core/constants`, `lib/core/theme`, `lib/core/router`, `lib/core/widgets`, `lib/providers`, `lib/features/home`).
  - Configured Riverpod 3.x with `ProviderScope` in `lib/main.dart`, `themeModeProvider` in `lib/providers/theme_provider.dart`, and `navigationIndexProvider` in `lib/providers/navigation_provider.dart`.
  - Built Material 3 light and dark themes (`AppTheme`, `AppColors`) with consistent `ColorScheme.fromSeed`, typography, inputs, cards, buttons, and navigation themes.
  - Created reusable design system widgets: `AppButton`, `AppTextField`, `AppCard`, `AppInfoBanner`, `AppLoader`, `AppEmptyState`, `AppErrorState`, `ResponsiveLayout`, and `AppNavigationShell`.
  - Implemented centralized routing (`AppRouter`) and `Day2ShellScreen` showcasing reactive Riverpod state, reusable form validation, and adaptive navigation across compact (`NavigationBar`), medium (collapsed `NavigationRail`), and expanded (extended `NavigationRail`) breakpoints.
  - Added widget tests covering Riverpod state updates, responsive breakpoints, and reusable component behaviors in `test/widget_test.dart`.
- **Files Added / Modified:**
  - `lib/main.dart`, `lib/app.dart`
  - `lib/core/constants/app_constants.dart`, `lib/core/constants/app_routes.dart`
  - `lib/core/theme/app_colors.dart`, `lib/core/theme/app_theme.dart`
  - `lib/core/router/app_router.dart`
  - `lib/core/widgets/app_button.dart`, `lib/core/widgets/app_text_field.dart`, `lib/core/widgets/app_card.dart`, `lib/core/widgets/app_loader.dart`, `lib/core/widgets/responsive_scaffold.dart`, `lib/core/widgets/widgets.dart`
  - `lib/providers/theme_provider.dart`, `lib/providers/navigation_provider.dart`
  - `lib/features/home/presentation/day2_shell_screen.dart`
  - `test/widget_test.dart`, `DEVELOPMENT_PROGRESS.md`, `CHANGELOG.md`
- **Tests Performed:**
  - `dart format --output=none --set-exit-if-changed .` → Passed (`17` files, `0` changed)
  - `flutter analyze` → Passed (`No issues found!`)
  - `flutter test` → Passed (`3/3` widget tests passed: `CampusFlowApp renders architecture overview and tabs`, `AppNavigationShell adapts across compact, medium, expanded`, and `AppButton disables tap while loading, AppTextField toggles, AppLoader renders`)
  - User verified application running on Flutter Android emulator.
- **Remaining Tasks / Known Issues:**
  - Authentication UI screens (`/login`, `/register`, `/forgot-password`) scheduled for Day 3.
- **Next Day:**
  - Day 3 – Authentication UI (login, registration, forgot-password screens, form validation, role-aware auth navigation).

## Day 3 – Authentication UI

- **Status:** Completed
- **Completed Tasks:**
  - Defined `UserRole` enum (`student`, `staff`, `technician`, `department_head`, `admin`) in `lib/models/user_role.dart` with `selfRegistrableRoles` strictly limited to `student` and `staff`.
  - Created `FormValidators` in `lib/core/utils/form_validators.dart` for full name, email, phone, password, confirm password, and required field validation.
  - Added `authSessionProvider` (`AuthSessionNotifier`) in `lib/providers/auth_provider.dart` to manage Day 3 UI auth session state and enforce non-privileged public registration.
  - Built shared `AuthScreenShell`, `LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`, and `RoleDestinationScreen` under `lib/features/authentication/presentation/`.
  - Updated `AppRoutes`, `AppRouter` (with `routeForRole` and role route guards), and `CampusFlowApp` to launch on `/login` and route cleanly per role.
  - Added unit and widget tests in `test/auth_test.dart` and updated `test/widget_test.dart`.
- **Files Added / Modified:**
  - `lib/models/user_role.dart`, `lib/core/utils/form_validators.dart`, `lib/providers/auth_provider.dart`
  - `lib/features/authentication/presentation/widgets/auth_screen_shell.dart`
  - `lib/features/authentication/presentation/login_screen.dart`
  - `lib/features/authentication/presentation/register_screen.dart`
  - `lib/features/authentication/presentation/forgot_password_screen.dart`
  - `lib/features/authentication/presentation/role_destination_screen.dart`
  - `lib/core/constants/app_routes.dart`, `lib/core/router/app_router.dart`, `lib/app.dart`
  - `test/auth_test.dart`, `test/widget_test.dart`, `DEVELOPMENT_PROGRESS.md`, `CHANGELOG.md`
- **Tests Performed:**
  - `dart format --output=none --set-exit-if-changed .` → Passed (`26` files, `0` changed)
  - `flutter analyze` → Passed (`No issues found!`)
  - `flutter test` → Passed (`13/13` unit and widget tests passed across `test/auth_test.dart` and `test/widget_test.dart`)
- **Remaining Tasks / Known Issues:**
  - Live Firebase Authentication, Firestore user profile persistence, and server-verified role loading are scheduled for Day 4.
- **Next Day:**
  - Day 4 – Firebase Authentication (connect Firebase, configure Firebase Auth, implement registration/login/logout/password reset, store user profiles in Firestore, implement secure role handling).

## Day 4 – Firebase Authentication

- **Status:** Completed
- **Completed Tasks:**
  - Connected Firebase project `campusflow-app-b2099` using FlutterFire CLI (`lib/firebase_options.dart`, Android + Web apps registered).
  - Added `firebase_core` (`5.1.0`), `firebase_auth` (`7.0.1`), and `cloud_firestore` (`7.1.0`) to `pubspec.yaml`.
  - Updated `android/app/build.gradle.kts` (`kotlin { compilerOptions { ... } }`, `minSdk = maxOf(flutter.minSdkVersion, 23)`, conditional `com.google.gms.google-services`) and `android/gradle.properties` (`kotlin.incremental=false` for cross-drive Windows builds).
  - Created `UserProfile` model (`lib/models/user_profile.dart`) matching the `users` Firestore collection schema with strict `UserRole` parsing.
  - Implemented `AuthRepository` and `FirebaseAuthRepository` (`lib/services/auth_service.dart`) for email/password sign-in, Student/Staff-only registration, Firestore profile persistence, password reset emails, sign-out, inactive-account checks, and Firebase Auth error mapping.
  - Wired `Firebase.initializeApp` in `lib/main.dart`, connected `authSessionProvider` (`lib/providers/auth_provider.dart`), and updated `LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`, and `RoleDestinationScreen` to use real Firebase Auth + Firestore-verified roles (removing the Day 3 preview dropdown).
  - Added and deployed `firebase/firestore.rules` and `firebase/firestore.indexes.json` to `campusflow-app-b2099` enforcing `student`/`staff`-only public registration and preventing client-side role or `isActive` tampering.
  - Expanded unit and widget tests in `test/auth_test.dart` using `FakeAuthRepository` and updated `test/widget_test.dart`.
- **Files Added / Modified:**
  - `pubspec.yaml`, `pubspec.lock`, `firebase.json`, `lib/firebase_options.dart`
  - `android/app/build.gradle.kts`, `android/settings.gradle.kts`
  - `macos/Flutter/GeneratedPluginRegistrant.swift`, `windows/flutter/generated_plugin_registrant.cc`, `windows/flutter/generated_plugins.cmake`
  - `lib/main.dart`, `lib/models/user_profile.dart`, `lib/services/auth_service.dart`, `lib/providers/auth_provider.dart`
  - `lib/features/authentication/presentation/login_screen.dart`, `register_screen.dart`, `forgot_password_screen.dart`, `role_destination_screen.dart`
  - `firebase/firestore.rules`, `firebase/firestore.indexes.json`
  - `test/auth_test.dart`, `test/widget_test.dart`, `DEVELOPMENT_PROGRESS.md`, `CHANGELOG.md`
- **Tests Performed:**
  - `dart format --output=none --set-exit-if-changed .` → Passed (`29` files, `0` changed)
  - `flutter analyze` → Passed (`No issues found!`)
  - `flutter test` → Passed (`16/16` unit and widget tests passed across `test/auth_test.dart` and `test/widget_test.dart` using `FakeAuthRepository`)
  - `flutter build apk --debug` → Passed (`build\app\outputs\flutter-apk\app-debug.apk`)
  - `firebase deploy --only firestore:rules --project campusflow-app-b2099` → Compiled and deployed successfully
- **Remaining Tasks / Known Issues:**
  - Ensure **Email/Password** sign-in provider is enabled in Firebase Console (`campusflow-app-b2099` → Authentication → Sign-in method) before testing live registration/login on an emulator.
  - Full role-specific dashboards are scheduled for Day 5.
- **Next Day:**
  - Day 5 – Role-Based Dashboards (Student, Staff, Technician, Department Head, and Admin dashboards with role-based routing).
