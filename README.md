# E-Bike Customer App — Setup Guide

## Setup (Same as Admin app)
1. Use the same Firebase project as the admin app (no new project required).
2. Run `flutterfire configure --out=lib/data/datasources/remote/firebase_options.dart` for this app to regenerate its Firebase options.
3. Firebase initialization is handled in `data/datasources/remote/firebase_bootstrap.dart`.
4. Run `flutter pub get`.
5. Run `flutter run`.

## Client login flow
- The admin creates a client document (username/password); those credentials are used to sign in to this app.
- After successful login the session is persisted locally on this device so the user remains signed in across app restarts.
- On first login the user completes an Info Form (name, phone, address, referrer).
- After submitting, the status becomes `pendingConfirmation`. The same information form remains editable until admin approval.
- When the admin confirms the client the app automatically navigates to the Dashboard in real time.
- Dashboard: next payment date, bike/battery info, cycle status (active/blocked), notifications list

## Existing features
- Passport, récépissé/séjour and proof-of-address upload, replacement, compression and preview.
- Firebase Cloud Messaging and local notification lifecycle (real-device background/tap/logout verification is still recommended).
- Payment history and message history; local read/unread state is per client.
- Bike, battery and rental details are controlled only by the admin.

## Clean Architecture
- `lib/presentation/`: screen, widget, notifier and UI state grouped by feature.
- `lib/domain/entities/`: SDK-independent entities; `usecases/`: application operations; `repositories/`: contracts.
- `lib/data/`: Firebase and preference adapters, DTO mappers and repository implementations.
- `lib/core/`: shared utility functions and dependency composition.

Presentation state and dependency injection use Riverpod 3 (Notifier, StreamProvider, FutureProvider); views consume providers and can override repository contracts in tests.
Presentation invokes application operations; domain depends on repository contracts,
and concrete Firebase implementations live outside the domain. Firebase initialization
is in the data layer. No real backend schema or access rules were changed by the refactor.

## Security Note
The same notes from the Admin app README apply here — plain text password, no Firestore Security Rules set yet. Once both apps are running, this should be addressed together.
