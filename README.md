# herhealth

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Social login (Google and Facebook)

The code is in `lib/services/social_login.dart`. Both buttons work like the email login:
Firebase signs the user in, then the app sends the Firebase ID token to the backend
(`POST /api/auth/firebase`). They only work after this one-time setup in the Firebase
console of project `herhealth-87b6b`:

**Google**
1. Authentication > Sign-in method > enable **Google**. (This is enough for the web app.)
2. Android: run `cd android` and `gradlew signingReport`, copy the **SHA-1**, add it in
   Project settings > Your apps > Android app > Add fingerprint.
3. Download `google-services.json` again and replace `android/app/google-services.json`.

**Facebook**
1. Create an app on developers.facebook.com (free) and add the "Facebook Login" product.
2. Firebase > Authentication > Sign-in method > enable **Facebook** with the App ID and
   App secret; copy the redirect address Firebase shows into the Facebook app settings.
3. Android: add the App ID and client token to `android/app/src/main/res/values/strings.xml`
   and the `meta-data` lines to `AndroidManifest.xml` as described in the
   `flutter_facebook_auth` package guide.

Until the setup is done the buttons show "… login is not set up for this app yet.
Please use email and password." and nothing else changes.

## App icon

The launcher icon is made from the official logo `assets/icon/herhealth_logo_original.png`.
After replacing the logo run:

    dart run tool/make_icons.dart
    dart run flutter_launcher_icons

## Nearby hospitals

The map uses free OpenStreetMap tiles (`flutter_map`), no Google Maps key. The hospitals
come from the backend (`GET /api/hospitals/nearby`), which asks OpenStreetMap.
