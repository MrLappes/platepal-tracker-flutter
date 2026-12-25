# Changelog

Notable changes to PlatePal Tracker are documented here, following [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.20.0] - 2026-12-25

### Added

- Quick weight check on the dish card after a meal photo: "How much was it?" with chips in real grams (the estimate itself, 150 / 250 / 400 / 600 g, or a typed weight), and an "Adjust ingredients" list with minus and plus. Calories and macros update at once, show a "~" until you confirm the amount, and the adjusted dish is what you log. The amount survives scrolling and reopening the chat; dishes you edited or saved yourself are never changed. Spoons, cups and pieces count with household sizes.
- App icon picker in the menu under Appearance (Android): besides the classic icon there are five Tilli icons – Neon, Beast mode, Ninja, Heavy lifter and 8-bit – each with a themed-icon version.

## [1.19.0] - 2026-12-21

### Fixed

- Chat answers that the model wrapped in a code block (or surrounded with extra text) were shown as raw JSON; they are now read correctly, broken or cut-off answers show their text or a short fallback, and tool replies are recognised whatever finish reason the provider sends.

### Changed

- Contact address for privacy, support and AI reports is now info@plate-pal.de.
- Chat redesigned in the app's angular look: Tilli avatars, cut-corner message panels, your messages on the right, mono labels, a full-size "agent details" button and square input controls. The AI label, AI notice, report flag and agent details stay on every AI answer; the notice under the input now wraps instead of being cut off.
- The assistant is called Tilli by default. A name that is already stored stays as it is.
- The chat welcome greets by name ("Hey, I'm Tilli") with a short line in the tone of the chosen persona; it still says it is an AI assistant.
- Your chat messages show an avatar: pick one of ten food buddies or upload your own picture, which stays on the device. Tap your avatar in the chat to change it.
- Every chat persona has its own default Tilli avatar (four new poses: checklist, dumbbell, protein shaker, fired up). A picture you picked still replaces it, and removing that picture now brings Tilli back.

## [1.18.0] - 2026-12-19

### Security

- Backend: aborted or broken AI streams are settled instead of cancelled; usage ledger survives account deletion; email verification (code and link) required for AI chat; server-side guard prompt, field allowlist, tool/image/size limits and OpenRouter `data_collection=deny`; trusted-proxy aware client IPs; global spend caps, token buckets and in-flight limits; session lifetimes; scrypt password hashing; persisted login/reset/verification throttles; no wildcard CORS and stricter response headers; storage key via env or systemd credential with row-bound `enc:v2`; log hygiene; request ids; AI report endpoint; account export and web deletion request; retention job; hardened systemd unit, Caddyfile, `deploy.sh` and `backup.sh`.

### Added

- Optional PlatePal accounts with email/password login, used for managed PlatePal AI and optional online dishes/future paid usage.
- PlatePal AI now requires a signed-in account; free monthly usage is tracked per account. BYOK still works with or without an account and the key is never sent to our backend.
- Optional online-dishes sync is all-or-nothing: one account-wide toggle mirrors every local dish online or keeps everything local. Turning it off removes your online dishes and shares; dishes shared with you can still be saved as local copies. Individual dishes can be shared with another PlatePal account by email.
- Account and online-dishes screens with login/logout, plan and usage display, the sync-all switch and email sharing.
- Offline-first cloud uploads: the app keeps working locally offline, uploads on Wi-Fi/ethernet by default, and only uses mobile data after the user enables "Sync over mobile data". Pending sync/removal runs when a permitted connection returns.
- Account management: change password (rotates other sessions), forgot-password flow with an emailed reset code when SMTP is configured, and in-app account deletion (requires password; removes the account, online dishes, shares and AI usage history while keeping local data).
- Server-side encrypted storage: cloud dish payloads are encrypted at rest with AES-256-GCM using a key from `PLATEPAL_TRACKER_STORAGE_KEY` or a generated `data/storage.key` (0600); existing plaintext dish rows are migrated on startup.
- AI settings model check: compares the configured model with the models offered by the API and suggests a newer or cheaper sibling, or warns when the model was retired.
- Optional recipe import from a public URL in chat: detects schema.org recipe data, estimates nutrition with the configured AI, and saves the result as a dish; the first URL import asks for explicit consent.
- Migrated UI imports to the standalone `material_ui` / `cupertino_ui` packages and upgraded Flutter plugins for Flutter 3.50.
- AI data consent: a friendly sheet explains what is sent, where it goes and that it is not used for training before the first AI request in each mode (PlatePal AI or own key). AI stays locked until you agree, consent can be withdrawn under Legal & privacy, and the AI client refuses to send anything without a valid consent.
- AI transparency: every AI answer carries an "AI-generated, may be inaccurate, not medical advice" label with an info sheet, and the chat input has a one-line notice.
- Report an AI answer from the flag icon or the long-press menu (wrong nutrition values, harmful advice, offensive, other). PlatePal AI reports go to the server with the request id; own-key reports open a prefilled email.
- Email verification for PlatePal accounts: verified state, resend email, 6-digit code entry and a friendly prompt when the chat needs a verified email. Registration asks to accept the terms and confirm age 16+ or parental consent.
- Export your account data and a link to delete your account on the web.
- Legal & privacy screen with Impressum, privacy policy, terms of use, AI notice, open-source licenses and AI consent management.
- Database migration tests for every released schema version.

### Changed

- Backend schema migrates in place: accounts, sessions, cloud dishes, email shares and password resets are added; anonymous device registration is retired; failed sign-ins are rate-limited per IP.
- README, in-app privacy policy and PRIVACY.md now describe accounts, managed AI and optional online-dish sync.
- Android: explicit INTERNET permission, cleartext traffic disabled, merged `queries` blocks, and cloud backup no longer includes the database, preferences or files (device transfer still does).
- The privacy screen links to the full policy on plate-pal.de; PRIVACY.md backup section updated.
- Chat agent settings and recipe URL import strings are now localized.

## [1.17.0] - 2026-12-16

### Added

- PlatePal AI managed chat: $2.00 free usage per UTC month without an API key. The app registers an anonymous device token, shows remaining usage and reset date, and talks to the managed backend (`https://tracker.plate-pal.de/v1`).
- AI settings screen with the free-tier card, live usage, plan/upgrade placeholder, and bring-your-own-key section kept as an option.
- Managed backend (`ai_backend/`): stdlib Python OpenRouter proxy with SQLite device/usage ledger, budget reservation, model allowlist, usage API and model evaluation tools.
- Default managed model is `google/gemini-3.5-flash-lite` (chosen from a two-stage Nutrition5k comparison for speed, ingredient accuracy and cost).

### Changed

- Chat welcome and conversation UI distinguish PlatePal AI from own-key chat and show clear budget/quota states.

## [1.16.1] - 2026-11-16

### Changed

- Version bump for a new internal Play upload attempt. No app changes since 1.16.0.

## [1.16.0] - 2026-10-01

### Added

- "Log food" button on the diary and meals screens: search saved dishes, pick from favorites or the 10 most recently logged dishes, scan a barcode, search Open Food Facts, or quick add.
- Quick add: log calories (and optional name, macros, fiber, meal type, date and time) without creating a dish.
- Edit diary entries (servings, meal type, date, time, notes), copy an entry to today or another date, and copy a whole meal from the previous day.
- Star button on dish cards to mark favorites.
- Recipe yield: set how many servings a dish makes (0.5 to 100). Dish lists and the log sheet show nutrition per serving, logging one serving records the recipe total divided by the yield, and the gram input uses the weight of one serving. Existing dishes keep a yield of 1; exports and backups include the yield.
- The chat assistant can propose diary entries ("Log 1.5 servings of Pasta as Lunch today – 640 kcal") for saved dishes or as a quick add. Nothing is logged until you tap Confirm; Edit opens the prefilled log sheet and Dismiss discards the proposal. Confirmed entries sync to Health Connect like manual ones.
- Automatic backup (Menu → Backup): daily or weekly full ZIP backups with photos, written when you open the app and one is due, to a folder you choose or the app's storage. The newest 5 automatic backups are kept; the screen shows the last backup and has "Back up now". A failed automatic backup is reported the next time you open the app.
- Import a dish shared from the PlatePal app (`platepaltracker://import-dish` links): the link is validated and opens a new, unsaved dish form with the name, description, servings and ingredient names filled in, and a banner to check the ingredients and amounts. Invalid links show an error.
- Menu entry "PlatePal – share meals with others" that opens the PlatePal app on Google Play.
- Help & feedback (Menu): send feedback by e-mail with the app version, or share a local diagnostic log of recent crashes (time, app version, error type, sanitized message, short stack). Nothing is sent automatically, and the log can be cleared.
- Full backup (.zip) export with the dish photos; importing it restores the photos.
- When a scanned barcode is not found: search by name, enter the product manually with the barcode filled in, or scan again. The empty meals screen also offers scanning and searching.

### Changed

- Portions are entered as servings (steps of 0.25, up to 20) or, when the dish weight is known, in grams or millilitres, with nutrition updating as you type.
- The diary groups entries by meal and shows localized meal names.
- Quick add accepts at most 10,000 kcal and 1,000 g per macro, like diary entries proposed by the chat.
- Choosing a backup folder checks that the app can write to it; otherwise the previous folder is kept.
- After a failed automatic backup, the next attempt is made the following day instead of on every app resume.

### Fixed

- Statistics show the calorie history whenever meals are logged; weight, BMI and body-fat charts explain how much data they need, and maintenance calories fall back to the profile.
- Product search shows clear errors (offline, timeout, rate limit, server) with a Retry button instead of raw error text.
- Imported meal logs without stored nutrition count one serving of the dish instead of the whole recipe.
- Editing an entry of a dish that changed after logging no longer offers a gram input that would record wrong amounts.
- Chat cards for saved dishes show nutrition per serving, like the log sheet; inspecting one edits the saved dish with its yield.
- Automatic backup rotation never deletes the backup it has just written.
- Photos restored from a backup for dishes skipped as duplicates are removed again.
- The last dish card on the meals screen is no longer covered by the buttons, and the diary's kcal unit is translated.

### Security

- Full backups only include image files from the app's own photo folder, and imports drop dish image paths that point anywhere else, so a crafted backup cannot pull private app files into later backups.
- Backup archives are checked against their real decompressed size, not only the sizes in the zip headers.
- The diagnostic log keeps only the first line of error messages and hides numbers with two or more digits.
- Dish links from PlatePal are rejected if they contain invisible or text-direction control characters.

## [1.15.0] - 2026-10-01

### Changed

- Calorie targets are no longer raised to 1200 kcal; targets below 1200 kcal show a warning to check your profile values and to seek medical supervision instead.
- Imports no longer limit how many items a section may contain; large imports write ingredients in one transaction and keep the screen responsive.
- Import results list at most 50 detailed errors per section and say how many more there are.

### Fixed

- Enable the HealthKit entitlement on iOS so Apple Health sync can be authorized; iOS 14 is now the minimum, and devices without HealthKit can still install the app.
- A profile that would produce a calorie target of 0 kcal or less is no longer saved, so custom macro splits are not lost.
- An ingredient with missing or non-numeric nutrition is skipped instead of being imported without it, and a database failure such as a full disk fails the ingredients section instead of reporting rolled-back rows as imported.

## [1.14.0] - 2026-10-01

### Added

- Log meals directly from a selected day in the calendar diary.
- Read the privacy policy in the app and in the repository.

### Changed

- Profile-based calorie targets use Mifflin-St Jeor while preserving custom macro splits.
- Follow the system theme and language by default; expand translations throughout the app.
- Improve Android release configuration, backup rules, and splash screen.
- Improve the meals screen, dish logging, statistics loading, and accessible controls.

### Fixed

- Correct dish nutrition calculations and make meal logs consistent across the diary, statistics, and import/export.
- Make barcode scanning and Open Food Facts searches more reliable and import product nutrients correctly.
- Correct calendar markers, daily summaries, profile editing, and weight/calorie statistics.
- Avoid duplicate AI replies and fix logging dishes suggested by chat.
- Make imports and restores safer with confirmation, pre-import backups, clearer results, and support for legacy profiles.
- Correct calories burned calculations for Health Connect and Apple Health.
- Show decimal numbers with the separator of the app language (for example 24,0 in German and Spanish).

### Security

- Store the AI API key in platform secure storage instead of ordinary preferences, with migration for older keys.
- Remove API keys and personal data from diagnostic logs; restrict custom AI endpoints and bound chat history.

### Removed

- Unused legacy screens, widgets, and services.
