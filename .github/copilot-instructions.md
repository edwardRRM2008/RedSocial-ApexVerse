# Copilot instructions

## Project commands

Run these from the repository root:

```bash
flutter pub get
flutter analyze
flutter test
flutter test test/auth_validator_test.dart
flutter test test/login_screen_test.dart --plain-name "login válido navega al feed y la pantalla de login desaparece"
flutter build apk
firebase emulators:start
```

`flutter_lints` is enabled through `analysis_options.yaml`; there is no separate lint script. `firebase emulators:start` starts the emulators configured in `firebase.json` (Auth, Firestore, Realtime Database, and the Emulator UI).

## Architecture

- `lib/main.dart` initializes Firebase with the generated `lib/firebase_options.dart` before launching `MyApp`. The app currently opens on `LoginScreen`.
- Authentication screens use `AuthService` for Firebase Auth operations and `AuthValidator` for local form validation. Successful login replaces the login route with `FeedScreen`.
- `FeedScreen` is the signed-in navigation shell: a bottom `NavigationBar` switches among the home feed, chats, communities, games, venues, and profile using an `IndexedStack`.
- `FeedRepository` currently returns no posts; the Firestore package is installed, but the feed is not backed by Firestore.
- Profiles are loaded and saved by `PerfilRepository` in the local SQLite database managed by `DBHelper`. Profile rows are keyed by Firebase UID; profile photos are copied to the app documents directory and stored as local paths. This is not cloud profile or image storage.
- `lib/widgets/apex_ui.dart` provides shared Apex page, card, section-title, avatar, and color helpers used by feature screens.
- Android and iOS Firebase options are generated in `lib/firebase_options.dart`; `firebase.json` configures local Firebase emulators.

## Repository conventions

- UI copy and most identifiers are Spanish. Keep user-facing messages in Spanish and follow the existing Spanish naming in related code.
- Use `package:redsocial/...` imports for internal Dart files.
- Screens receive service/repository dependencies through their constructors where available. Preserve that seam so widget tests can supply lightweight fakes; keep Firebase-specific error-to-message mapping in `AuthService.messageForError`.
- Keep feature data access in the existing service/repository layer where one exists. Do not treat demo feed data or SQLite profile data as remote Firebase data.
- Widget tests are in `test/`, use `flutter_test`, and commonly locate controls by stable `Key`s. Repository and validation tests are also under `test/`.
- Reconfigure platform Firebase setup with FlutterFire CLI when adding a supported platform or changing Firebase app configuration; `firebase_options.dart` is generated and should not be hand-edited.
