# PlatePal Tracker Privacy Policy

Effective date: 2026-12-16

## At a glance

PlatePal Tracker is an offline-first nutrition tracker. Local meals and your own API key need no account, and the app has no analytics, advertising, or tracking SDKs. Optional PlatePal accounts, managed AI and online dishes contact our backend only when you choose them; other network features below contact their providers when used.

## Data on your device

Dishes, meal logs, profile information (including body measurements), goals, chat history, and settings are stored on your device in SQLite or SharedPreferences. Saved food photos may also be kept in app storage. The API key you enter is stored using the platform's secure storage and is never sent to our backend; legacy keys in SharedPreferences are migrated when possible. A PlatePal account session token is also kept in secure storage, and your account email is kept in app preferences.

## AI chat

AI chat has two optional modes. With your own API key, your key stays in platform secure storage and is sent only to the provider you configured; we do not receive those requests. When used, your chat messages, attached images, and, when relevant, conversation history, your profile, meal logs or nutrition summaries, and saved dishes are sent to that provider, which handles them under its own privacy policy. With PlatePal AI, you sign in with a PlatePal account and requests go through our managed backend to its AI provider; we store your account email, monthly usage cost and request metadata, not your chat prompts.

## PlatePal accounts and online dishes

Using PlatePal AI requires a PlatePal account with your email and password; optional online dishes use the same email across the PlatePal apps. On our backend we store your email, a password hash, session tokens and monthly AI usage cost; cloud dish contents are encrypted at rest with AES-256-GCM using a server-side key. Passwords are hashed, never stored in plain text. Your own API key is never sent to or stored on our server. Dishes are uploaded only while you have turned on the account-wide online sync toggle; uploads wait for Wi-Fi/ethernet by default and only use mobile data when you enable that option; turning sync off removes your online dishes and shares from the server. Sharing a dish sends it to the PlatePal account with the email you enter. You can change your password, request an emailed reset code when email delivery is configured, or delete your account in the app; deletion removes the account, online dishes, shares and AI usage history. For PlatePal Tracker this simple backend is used for now; PlatePal itself uses Firebase accounts with the same email identity.

## Open Food Facts

When you search for food or scan a barcode, the app sends your search text or barcode number and selected filters to world.openfoodfacts.org. Product information and images can be downloaded from Open Food Facts.

## Health Connect and Apple Health

With your permission, the app reads calories burned (total and active on Android, active and basal on iOS) from Health Connect or Apple Health and writes nutrition for meals you log to that service. Readings are cached on this device and used for in-app energy and goal calculations; the app does not include Health readings in AI requests or send them to a developer server. Health Connect and Apple Health control their own stored records.

## External links and images

The Contributors screen loads avatar images from GitHub's avatars.githubusercontent.com. Opening GitHub, the online policy, other external websites, or remote product images contacts those services, which may see your IP address and process requests under their own policies.

## Export and import

Export files (JSON, CSV, or a ZIP full backup that also contains your dish photos) are created locally when you choose to export; you can share them using your device. Import reads a file you choose and creates a local pre-import backup first, unless you explicitly continue when backup creation fails. Nothing is uploaded to us. If you turn on automatic backup, the app also writes full ZIP backups to a folder you choose (or to app storage) when one is due and keeps the newest five. Links from the PlatePal app only fill in a new dish form; nothing is saved until you save it.

## Diagnostic log and feedback

If the app hits an unexpected error, it saves a short technical record on your device: time, app version, error type, a shortened error message and the code location. Text that may contain personal data, such as quoted values, email addresses, keys and measurements, is removed, and only the last 20 entries are kept. The log is never sent automatically. It leaves your device only if you choose Report a problem in the menu and share it with an app you pick; Clear diagnostic log deletes it. Send feedback opens your email app, and nothing is sent until you send the email yourself.

## Android backup

Android cloud backup does not include the app's database, preferences (which hold your chat history and cached Health calorie readings) or files, and the secure-storage files with your API key and session token are always excluded. Android's device-to-device transfer may still move the database and preferences to a new phone during a phone upgrade. Use the app's own export or backup to keep a copy.

## Delete your data

In Profile, Reset App deletes the SQLite database, SharedPreferences, and saved API key on this device. Uninstalling removes app-private data. Reset does not remove saved images, exported or pre-import backup files, copies shared elsewhere, Health Connect or Apple Health records already written, or system backups; remove those separately where applicable. Reset also does not delete your PlatePal account, online dishes stored on our server or AI usage history; use Delete account in the app (password required) to remove them, or contact us if you cannot sign in.

## Children

PlatePal Tracker is not intended for children. The app has no age verification; a parent or guardian should supervise use, especially before enabling external services or sharing sensitive information.

## Changes to this policy

We may update this policy when the app changes. The effective date above shows when this version took effect; review the current policy in the app or GitHub repository.

## Contact

For privacy questions, email [mike.busam@plate-pal.de](mailto:mike.busam@plate-pal.de) or open a GitHub issue at [github.com/MrLappes/platepal-tracker-flutter/issues](https://github.com/MrLappes/platepal-tracker-flutter/issues). We cannot access data kept only on your device; use the app and platform controls above to delete it. For account or online-dish deletion, contact us at the address above.
