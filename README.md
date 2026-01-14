# 90-Second Journal

A calm, offline-only journaling app built with Flutter. All entries are encrypted and stored locally on-device using Hive. No accounts, no cloud, and no network access.

## Features
- Offline-first journaling with three-line entries
- Local-only encryption (Hive AES) with key stored in Android Keystore
- Daily prompt rotation with an “Inspire me” override
- Searchable history and editable entry detail
- App lock with biometrics or PIN
- Daily reminder notifications (local-only)
- Export entries to a single TXT file via the share sheet

## Project Structure
```
lib/
  main.dart
  app.dart
  models/
  services/
  storage/
  screens/
  widgets/
  utils/
assets/prompts.json
```

## Getting Started

### Run
```bash
flutter pub get
flutter run
```

### Build
```bash
flutter build apk
flutter build appbundle
```

## Privacy
- No server required; all data stays on-device.
- No accounts, analytics, ads, or crash reporting.
- Export is optional and user-initiated.

## Notes
- No Android INTERNET permission is requested.
- Notifications and biometrics request only required Android permissions.
- App lock enables Android FLAG_SECURE to hide content in app switcher.
# 90-sec-Journal
android app - 90 sec journal 
# 90-Second Journal (Offline-Only)

A private micro-journal for Android:
- 1 daily prompt
- 3 short lines
- mood + tags
- **offline-only** local storage (no cloud, no account)
- optional app lock (PIN/biometrics)
- optional daily reminder notification

## Privacy & Offline Guarantee
**Non-negotiable:**
- No account / login
- No cloud sync / online storage
- No analytics / ads / crash reporting
- No network calls
- App works in airplane mode
- Journal data stays on-device

> Export is optional and user-initiated.

---

## Repo Structure
