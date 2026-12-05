# redsocial

A new Flutter project.

## Google Maps

The Sedes screen uses Google Maps and requires an API key with the Maps SDK for
Android and Maps SDK for iOS enabled. Restrict the key to this app's Android
package/signing certificate and iOS bundle identifier.

Add the key locally; these files are ignored by Git:

- `android/google-maps.local.properties`:
  `GOOGLE_MAPS_API_KEY=your-key`
- `ios/Flutter/GoogleMaps.local.xcconfig`:
  `GOOGLE_MAPS_API_KEY = your-key`

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
