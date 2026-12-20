# PlatePal Tracker

PlatePal Tracker is an open-source, local-first nutrition diary. Log meals, compare daily nutrition with your goals, and keep control of your data. An account is optional: local tracking and bring-your-own-key AI work without one.

## Features

- **Meals and dishes:** Create dishes from ingredients and log them for breakfast, lunch, dinner, or snacks. Scan barcodes or search Open Food Facts for products.
- **Calendar diary:** Review meals and daily calories, protein, carbs, fat, and fiber against your targets; use **Log meal** to add an entry for a selected day.
- **Personal goals:** Calculate calorie and macro targets from your profile with the Mifflin-St Jeor formula, then customize the macro split.
- **Statistics:** See weight trends and calorie intake over time.
- **Optional AI chat:** Use PlatePal AI with **$2 free usage every month** after signing in with a PlatePal account, or bring your own OpenAI or OpenAI-compatible API key with or without an account. The screen also shows a disabled “unlock more usage” button for the upcoming monthly plan.
- **Optional online dishes:** One global toggle mirrors all local dishes to your PlatePal account or keeps everything local; turning it off removes your online copies. Cloud dish contents are encrypted at rest on the server (AES-256-GCM). Individual online dishes can be shared by email with another PlatePal account. BYOK keys never leave the device.
- **Offline-first sync:** Everything works offline. Online dish uploads wait for Wi-Fi/ethernet by default; mobile data uploads only after you turn on **Sync over mobile data**, and pending changes retry when a permitted connection returns.
- **Account management:** Change your password, request a password reset code by email (when the backend has SMTP configured), or delete your account in the app. Deleting removes the account, online dishes, shares and AI usage history; local dishes and logs stay on the device.
- **Optional recipe import:** Paste a public recipe URL in chat and the assistant extracts the recipe, estimates nutrition with AI, and saves it as a dish (first use asks for consent).
- **Model check:** AI settings compare your configured model with the API's model list and warn about retired or newer/cheaper models.
- **Optional health connection:** Read calories burned from Health Connect (Android) or Apple Health (iOS), and write logged meal nutrition with your permission.
- **Your data:** Export and import JSON or CSV. Imports create a local backup for undo; if backup creation fails, you can choose whether to continue without one.
- **Your preferences:** Choose English, Spanish, or German and a light, dark, or system theme.

Meal logging and your data work locally. Product lookup, AI chat, and health integrations depend on their respective services and permissions. Nutrition targets and AI suggestions are informational, not medical advice.

## Screenshots

<p align="center">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/1_meals.png" width="170" alt="Meals">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/2_calendar.png" width="170" alt="Calendar">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/3_log_meal.png" width="170" alt="Log meal">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/4_statistics.png" width="170" alt="Statistics">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/5_macros.png" width="170" alt="Macros">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/6_profile.png" width="170" alt="Profile">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/7_open_source.png" width="170" alt="Open source, free forever, bring your own key">
</p>

The release workflow captures these screens on a 1080x2400 emulator, renders the
phone mockups, uploads them to the Google Play listing, and attaches the raw
captures. `.github/workflows/screenshots.yml` can also be started manually; a
push to `ci/screenshots` refreshes the committed images. The layout and copy
live in `tool/screenshots/spec.json`. See the
[store image requirements](fastlane/metadata/android/en-US/images/README.md).

## Getting Started

Use [Flutter stable 3.35 or newer](https://docs.flutter.dev/get-started/install) and a configured Android device or emulator (or an iOS development setup). CI installs Flutter from the stable channel. The project declares Dart SDK `^3.7.0`; Flutter includes Dart.

```bash
git clone https://github.com/MrLappes/platepal-tracker-flutter.git
cd platepal-tracker-flutter
flutter pub get
flutter gen-l10n
flutter run
```

Run the tests with `flutter test`. App code lives in `lib/`, localization sources in `lib/l10n/`, and unit/widget tests in `test/`.

## AI Setup

AI chat is optional and has two modes:

- **PlatePal AI (managed, $2 free per month):** Sign in with a PlatePal account in **PlatePal account** (Menu → Data management), then tap **Use PlatePal AI** in the AI settings or on the chat welcome screen. Chat requests go to the managed backend (`https://tracker.plate-pal.de/v1`). Every PlatePal account gets $2.00 of included usage per UTC month; remaining usage and reset date are shown in the AI settings and account screen. When the quota is used up the app tells you to wait for next month or switch to your own key.
- **Bring your own key:** Enter your own OpenAI API key or an API key for an OpenAI-compatible service and choose a model. The key is kept in platform secure storage and is never sent to the PlatePal backend; no project-root `.env` file is needed. BYOK works with or without an account. Custom endpoints must use HTTPS; HTTP is allowed only for local development hosts (localhost, loopback, or the Android emulator's `10.0.2.2` alias). Provider charges and their own privacy terms may apply.

The AI settings show a disabled **Unlock more usage — coming soon** button for the future monthly paid plan. The managed backend lives in [`ai_backend/`](ai_backend/) (small Python proxy to OpenRouter with SQLite account/usage tracking, encrypted optional online dishes and account management). Scanning/searching Open Food Facts does not require an OpenAI key.

## Accounts and online dishes

PlatePal accounts are optional and only needed for PlatePal AI or online dishes. They use your email as identity across the PlatePal apps; PlatePal itself uses Firebase, while PlatePal Tracker currently uses its own simple backend (`ai_backend/`). Passwords are hashed on the server. Your own API key is never uploaded or stored there.

Open **Online dishes** (Menu → Data management) after signing in to:

- turn the account-wide **Sync all dishes online** toggle on to mirror every local dish to your account, or off to upload nothing and remove your online dishes and shares,
- choose whether sync may use mobile data (off by default: Wi-Fi/ethernet only; offline use keeps working locally and pending sync retries later),
- share an individual online dish with another PlatePal account by entering its email (for now, the other account sees it when it uses the same email),
- save a dish shared with you as a local copy.

Account management in the same screen: change your password, use **Forgot password?** to request an emailed reset code (requires SMTP settings on the backend), or **Delete account** (requires your password and removes the account, online dishes, shares and AI usage history; local data remains).

The in-app account description and [privacy policy](PRIVACY.md) cover what is stored on our backend.

## Health Connect and Apple Health

With your permission, PlatePal reads calories burned and writes nutrition from logged meals to Health Connect on Android or Apple Health on iOS. On Android it reads total and active energy when available; on iOS it reads active and basal energy. Availability depends on the device and health service configuration. Health access is optional and does not require an API key.

## Privacy

There is no advertising or tracking, and local tracking needs no account. Meals, profile information, and settings are stored locally. Optional PlatePal accounts store email, password hash, session tokens and monthly AI usage cost on our backend; online dishes are uploaded only while online sync is enabled (and only over Wi-Fi/ethernet unless mobile data is allowed), cloud dish contents are encrypted at rest with AES-256-GCM, turning sync off removes them, and sharing is by email. BYOK keys stay in platform secure storage and are never sent to our backend. Optional AI chat sends relevant messages and context to the chosen provider (PlatePal AI's managed backend stores metadata and usage costs, not prompts), and product searches/barcodes go to Open Food Facts. Platform backups may also copy local data. Read the [privacy policy](PRIVACY.md) for details and deletion guidance.

## Contributing

Open an issue to discuss bugs or proposed changes. To contribute code, fork the repository, work on a feature branch, add or update relevant tests and localization strings, run `flutter test` and `flutter analyze`, then open a pull request.

## License

PlatePal Tracker is licensed under GPL-2.0. See [LICENSE](LICENSE).

## Acknowledgments

- Flutter team for the framework
- OpenAI for the optional AI integration
- Open Food Facts for product data
- Material Design for UI guidelines
- Community contributors

## Support

For problems or questions, [open an issue](https://github.com/MrLappes/platepal-tracker-flutter/issues).
