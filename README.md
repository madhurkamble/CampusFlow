# CampusFlow – Smart College Operations Platform

CampusFlow is a Smart College Operations and Complaint Management Platform built with **Flutter**, **Firebase**, and an external **AI prioritization API** (priority recommendation only).

> **Important Note:** CampusFlow is an operations and maintenance management tool. It is **not** an emergency response service.

## Features (Planned & In Progress)

- **Role-Based Access Control:** Separate dashboards and permissions for Students, Staff, Technicians, Department Heads, and Administrators.
- **Complaint Lifecycle Management:** Submit complaints with descriptions, photos, and campus location; track real-time status history through verification/closure.
- **AI-Assisted Prioritization:** External AI API (Google Gemini or OpenAI via Firebase Cloud Functions) recommends `HIGH`, `MEDIUM`, or `LOW` priority with an explanation, with full admin approval/override controls and graceful fallback when unavailable.
- **Department & Technician Assignment:** Rule-based department mapping and workload-aware technician assignment.
- **Notifications & Analytics:** Push/in-app notifications and operational analytics.

## Technology Stack

- **Frontend:** Flutter, Dart, Material 3, Riverpod
- **Backend & Database:** Firebase Authentication, Cloud Firestore, Firebase Storage, Firebase Cloud Functions
- **AI Integration:** External AI API (priority recommendation only, called securely from backend Cloud Functions)
- **CI/CD:** GitHub Actions (Flutter CI, Firebase CI, Android Debug APK Build)

## Project Structure

```text
CampusFlow/
├── lib/
│   ├── core/
│   ├── models/
│   ├── services/
│   ├── providers/
│   ├── features/
│   │   ├── authentication/
│   │   ├── student/
│   │   ├── staff/
│   │   ├── technician/
│   │   ├── department_head/
│   │   ├── admin/
│   │   ├── complaints/
│   │   ├── notifications/
│   │   └── analytics/
│   └── main.dart
├── firebase/
│   └── functions/
├── assets/
├── test/
├── docs/
└── .github/workflows/
```

## Prerequisites

- Flutter SDK (tested with Flutter 3.38.7 / Dart 3.10.7)
- Android Studio & Android SDK (for Android emulator/device builds)
- Git & GitHub CLI (`gh`)

## Getting Started

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Run static checks and tests:
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```
3. Launch the app on an emulator, Chrome, or connected device:
   ```bash
   flutter run
   ```

## GitHub Actions

- [`.github/workflows/flutter_ci.yml`](.github/workflows/flutter_ci.yml): Checks formatting, runs `flutter analyze`, and executes `flutter test`.
- [`.github/workflows/android_build.yml`](.github/workflows/android_build.yml): Builds the Android debug APK and uploads it as a workflow artifact.
- [`.github/workflows/firebase_ci.yml`](.github/workflows/firebase_ci.yml): Validates Firebase Functions linting and tests once `firebase/functions` is initialized.

## Documentation

- [`DEVELOPMENT_PROGRESS.md`](DEVELOPMENT_PROGRESS.md): Daily implementation and test log.
- [`CHANGELOG.md`](CHANGELOG.md): Day-by-day summary of project changes.
