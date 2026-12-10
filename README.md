# HerHealth app (patients and doctors)

Flutter app for Android, iOS and web. Login is Firebase email/password; all data comes from the HerHealth backend.

```powershell
# Development (backend must be running on http://localhost:8080)
powershell -ExecutionPolicy Bypass -File .\run-frontend.ps1

# Production builds: always pass the real API address
flutter build web --release --dart-define=API_BASE_URL=https://api.your-domain
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.your-domain
```

- Checks: `flutter analyze` and `flutter test`
- Realtime Database security rules: `database.rules.json` (deploy with `firebase deploy --only database`)
- Admin accounts cannot use this app; they use the [admin panel](../admin/).

Full guides: [HOW_TO_RUN.md](../HOW_TO_RUN.md), [DEPLOYMENT.md](../DEPLOYMENT.md)
