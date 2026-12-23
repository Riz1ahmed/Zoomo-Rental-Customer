# Cycle Rider

Cycle Rider is the Android companion app for Cycle Admin. It gives riders a simple way to submit onboarding information, follow their rental, view payments, and receive updates from the rental operator.

## Features

- Admin-provisioned rider accounts and persistent sign-in sessions.
- Rider information form with live validation; information and documents can be updated while waiting for admin approval.
- Passport, residence-permit and proof-of-address upload, with photo compression and document replacement.
- Rental dashboard showing bike ID, rental details, next payment date and cycle status (active or blocked).
- Flexible battery lists with clear main-battery indicators.
- Payment history, message history and push notifications, including battery changes and account status updates.
- Responsive sign-in layout, consistent dialogs and user-friendly validation feedback.

## Technology

Flutter/Dart, Riverpod 3 for state management and dependency injection, Firebase (Cloud Firestore, Cloud Storage and Cloud Messaging), SharedPreferences, Freezed and JSON serialization. The app follows Clean Architecture:

- `lib/presentation/` — feature screens, UI widgets and state.
- `lib/domain/` — entities, repository contracts and use cases.
- `lib/data/` — Firebase and local preference adapters, DTOs and repositories.
- `lib/core/` — shared utilities and dependency composition.

## Local development

1. Install Flutter and an Android SDK, and check setup using `flutter doctor`.
2. Configure an authorized Firebase test project shared with the companion Admin app. Use the FlutterFire CLI to configure this app’s Android package and Firebase options:
   ```sh
   flutterfire configure --out=lib/data/datasources/remote/firebase_options.dart
   ```
3. Install dependencies, run checks, and launch the app:
   ```sh
   flutter pub get
   flutter analyze
   flutter test
   flutter run
   ```
4. To create a release-mode APK locally:
   ```sh
   flutter build apk --release
   ```

## Download

Open the [GitHub Releases](https://github.com/Riz1ahmed/Zoomo-Rental-Customer/releases) page and select the APK for your desired version under **Assets**. This release is intended for controlled testing on Android. Use an authorized test environment and non-sensitive test data only; it is not production-ready or intended for handling real personal documents.
