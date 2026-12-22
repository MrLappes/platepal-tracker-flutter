# Google Play Console – Data safety, Health apps, content rating and audience

Version 2026-12-22. Answers for the Play Console form. Based on the privacy policy (docs/legal/privacy.en.md, version 2026-12-22).

<!-- DRAFT: not yet approved by the operator; check every answer against the deployed build before submitting. -->

Play's definitions: "collected" means data transmitted off the device to the developer or a third party. Data that is processed only on the device is **not collected** and does not need a declaration. "Shared" means transferred to a third party. Optional data should be declared as such.

## 1. Top-level answers

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | Yes (only when optional online features are used) |
| Is all user data encrypted in transit? | Yes. All server calls use HTTPS/TLS. |
| Can users request that their data is deleted? | Yes. In-app (account settings) and a web link (https://plate-pal.de/tracker/delete-account) |
| Do you provide a way to delete data without an account? | Local data: Reset App on the device or uninstall. Account data: web link. |
| Is data collected for advertising, analytics or fraud prevention? | Fraud/abuse prevention only (usage limits, rate limits and, when switched on, the Play Integrity check). No advertising, no analytics. |
| Does the app have an account? | Yes, optional. The local app works without one. |

## 2. Data types

Columns: Collected (C) / Shared (S), Required or Optional, Purpose, Notes.

| Play data type | C / S | Required or optional | Purposes | Notes |
|---|---|---|---|---|
| Personal info → Email address | C | Optional (only for an account, for dish sharing the recipient's address, and when a signed-out user reports content) | Account management, Account security, Communications (verification, password reset, receipt and decision of a report), Sharing with recipients | Recipient e-mail for sharing is entered by the user. A signed-out in-app report asks for the reporter's name and e-mail address (the web report form does too); a signed-in report uses the account. Declare under Personal info → Email address. |
| Personal info → User IDs | C; S for the community handle | Optional (only with an account; required for managed AI; the handle only with a community profile) | Account management, Fraud prevention, security, and abuse prevention | Account ID (managed AI requires a verified account). The account ID is not shared. The community handle is shown publicly on approved posts. |
| Personal info → Other info | C and S (to OpenRouter and the model provider) | Optional (only when managed AI receives profile context) | App functionality | Age and gender are sent as AI profile context. Name is not collected. |
| Health and fitness → Health info | C and S (to OpenRouter and the model provider; only when managed AI receives health-related context) | Optional (user chooses to use AI and to include profile or meal context) | App functionality (AI answers) | Body weight, height and goals sent to managed AI when included. Health Connect data is **not** sent (stays on device, so not collected). Fields sent when the AI requests profile context: age, gender, height, weight, activity level, fitness goal, diet type, allergies, dislikes, cuisine preferences (no name or e-mail). |
| Health and fitness → Fitness info | C and S (to OpenRouter and the model provider; only when managed AI receives profile context) | Optional | App functionality | Conservative choice: activity level and fitness goal are sent as AI profile context. Calorie burn read from Health Connect, water entries, rest days and streak settings stay on the device (not collected); writing water to Health Connect happens on the device. |
| Photos and videos → Photos | C and S (to OpenRouter and model provider for AI chat; publicly for community posts) | Optional (user attaches a meal photo to AI chat, or adds a photo to a community post) | App functionality (meal estimation; sharing recipes) | AI chat photos are shared with the AI providers listed in the privacy policy. A community post photo is stored on our server, re-encoded with all metadata removed, and shared publicly (at plate-pal.de/recipes and in the apps) only after the operator has approved the post. |
| Messages → Other in-app messages | C and S (AI providers) | Optional (AI chat) | App functionality | Chat messages sent to managed AI. Local chat history is not collected. |
| App activity → Other user-generated content (PlatePal connection) | C | Optional (user connects a PlatePal account) | Account management, App functionality | Pseudonymous reference (HMAC) to the PlatePal account, connection date, and plates the user sends to the inbox (name, description, ingredient names), kept 30 days. Covered by the user-generated content and user ID declarations; no new data type. |
| App activity → Other user-generated content | C (dish sharing, optional cloud dishes stored encrypted without photos, AI reports comment); C and S (community posts: title, caption, ingredients, optional nutrition values; reports about content) | Optional | App functionality, Other (malfunction reports, moderation and notices) | Shared dishes and AI reports with optional comment. Community posts are user-generated content, optional, and shared publicly after approval. Reports about posts hold the reporter's explanation (in the app, the account identifies the reporter). The pre-screening model runs on the operator's own hardware, so it is not a third-party recipient. |
| Personal info → Name | C (reporter name for a signed-out report); C and S (display name of a community profile, shared publicly with approved posts) | Optional (only with a community profile or a signed-out report) | App functionality, Communications | The reporter name is not shared with the author. The display name is public once the first post is approved. The handle is public too (declare under User IDs). |
| App info and performance → Crash logs / Diagnostics | Not collected automatically | — | — | The diagnostic log stays on device and is sent only when the user chooses to share it with an app. Declare only if it is sent off-device by the user; not required otherwise. |
| Search and product lookup (Open Food Facts) | S (to Open Food Facts) | Optional (user searches or scans) | App functionality | Search text and barcode are sent to Open Food Facts. Declare as App activity → Other user-generated content, shared. Conservative choice: declare as shared. |
| App activity → Weekly meal plans | Not collected | — | — | Meal plans are stored only on the device. A weekly plan requested in the chat is an ordinary AI chat message (Messages row above), sent only when the user sends it; the proposal is saved to the local plan only after the user taps save. The first-launch introduction stores profile basics locally and sends nothing. No new data type. |
| Device or other IDs | Not collected | — | — | No advertising ID. |
| Play Integrity API (Android, only while PLATEPAL_TRACKER_PLAY_INTEGRITY=1 on the server) | Processed by Google; verdicts not stored by us | Required for sign-in and managed AI while switched on | Fraud prevention, security, and compliance | Google Play services creates a token on the device, our server has Google decode it and stores neither token nor verdict. Check the Play Console form wording for the Play Integrity API when enabling it (Google documents the API as its own processing); declare Security/fraud prevention as a purpose if the form asks. |
| Location, contacts, financial info, calendar, files and docs | Not collected | — | — | No such access. |

IP addresses when the public showcase is read without an account are used for rate limits and a monthly recipient count as keyed hashes only; they are not stored in readable form and are not a separate Play category.

Not declared: IP addresses in server logs are processed for security (Art. 6(1)(f) GDPR) and are not separate Play categories when not used for profiling. The backend stores only a salted hash of the IP address for rate limiting and keeps logs 14 days; no declaration needed beyond the categories above.

## 3. Purposes

Use only the purposes Play lists (never Personalization): App functionality, Account management, Security/fraud prevention, Communications, Personalization (not used), Advertising or marketing (not used), Analytics (not used).

## 4. Data deletion section

- Deletion method: in-app and web.
- Web link: https://plate-pal.de/tracker/delete-account
- Data that may be retained after deletion: pseudonymised usage records up to 13 months; AI reports up to 6 months (deleted immediately with the account); the moderation decision log without content up to 3 years and notices up to 12 months (reporter name and e-mail address cleared after 6 months); backups 14 days.
- Community data (profile, posts, photos) is deleted with the account. "Leave community" deletes it and keeps the account. A deleted post is gone from the site and the API within one hour.

## 5. Health apps declaration

The app uses Health Connect (Android) and Apple Health (iOS). Answer "Yes" to the health app declaration, selecting the category **Nutrition and diet / fitness and wellness**. Explain:

- Reads: total and active calories burned (Android); active and basal energy (iOS).
- Writes: nutrition values for meals the user logs, only if the user turns this on.
- Writes: hydration (WRITE_HYDRATION) for water the user logs, only after the user turns on "Write water" in the app's Health settings; the permission is requested at that moment, separately from the others. Edits and deletes in the app update or remove the record the app wrote (client record id). The app does not read hydration.
- Permission declaration text for WRITE_HYDRATION (Play Console): "PlatePal Tracker lets users log the water they drink. If the user turns on 'Write water', each entry is saved to Health Connect as a hydration record so other health apps can show it. The data stays on the device and is not sent to our servers or AI providers."
- No sale, no advertising, no use for credit, insurance or employment decisions.
- Health data is not sent to developer servers or AI providers.
- Withdrawal: Health settings and Legal and privacy offer "Disconnect health data": all reads and writes stop, cached readings are deleted and the Health Connect permission is revoked (Android).
- Limited-use statement: the Health Connect policy page we fetched (2026-12-19) does not contain a separate limited-use statement, but the Google Health API policy requires one for Health API data. Including the statement in the privacy policy (section 7) is the conservative choice.

Google Play's Health Connect permissions policy (support.google.com/googleplay/android-developer/answer/12991134) lists the approved use cases (fitness and wellness, among others). Our use is fitness and wellness (calorie targets). Request only the permissions the app actually uses.

## 6. Generative AI

- The chatbot in the app generates text and can analyse images. Google's AI-Generated Content policy covers text chatbots where the AI interaction is central, and image generation. The meal photo analysis is text output, not image generation. Decision: treat the app as covered (conservative) and comply fully.
- Required: an in-app way to report offensive AI content without leaving the app. The app has the "report" action (see docs/legal/ai-notice.en.md); verify the label and the route in the deployed build.
- Keep records of how the models are tested (the eval set in `ai_backend/` and `test/` helps here) and be ready to provide them on request.

## 7. Content rating and target audience

- Content rating questionnaire (IARC): The app now contains user-generated content that is shared publicly (community posts with photos, moderated before publication) and the Discover view. Declare user-generated content and that users share content with each other; there is no chat between users. There is a generative AI chat. Answer "Yes" to the AI and "Users interact" questions only if the form asks about AI chat or shared content. Expected rating: low maturity (for example PEGI 3 / Everyone).
- Target audience: **13 and older** for the app; the community is strictly 16+ (self-declaration in the app, no parental-consent route). Do not select "Designed for families". Reason: account creation and managed AI require age 16 or parental consent (see privacy policy section 11), and the health features are not designed for children. The local diary can still be installed by anyone.
- Ads: No ads. Declare "Contains no ads".

## 7a. User-generated content policy

| Play requirement | How the Tracker meets it |
|---|---|
| Terms accepted before creating user content | The community rules (https://plate-pal.de/recipes/rules) are accepted when the profile is created and before the first post |
| Objectionable content defined and prohibited | Community rules, section 3 |
| Ongoing moderation | Every public post is approved by a human before it appears; notices for all posts |
| In-app report for content | "Report" in the menu of every post; profiles are reported with the web form at plate-pal.de/recipes/report or by e-mail to info@plate-pal.de |
| In-app block | "Block" in the menu of every post (hides the author on this device only), separate from "Report" |
| Account deletion in-app and by web link | Exists; covers community data |
| Review without an account | Discover is readable after turning the community on; the review notes explain how to reach Report and Block |

## 8. Other declarations

- News app: No.
- COVID: No.
- Government app: No.
- Financial features: No (no payments, no donation link; it was removed in 1.18).
- Data safety section is also consistent with privacy policy (docs/legal/privacy.en.md) and terms (docs/legal/terms.en.md).
- Store listing and declaration privacy policy URL: https://plate-pal.de/tracker/privacy (not the old web.app address).
- Account: e-mail address and password with e-mail verification; no sign-in with external accounts (the PlatePal connection is not a sign-in).
- Health Connect justifications: READ_ACTIVE/TOTAL_CALORIES_BURNED compare calories eaten with calories burned; WRITE_NUTRITION saves logged meals only after the user turns it on; WRITE_HYDRATION see section 5. Functions: nutrition and weight management, activity and fitness.
- Target audience currently 16-17 and 18+, which matches the account minimum age of 16.

## 9. Before submission checklist

- [ ] Confirm the profile fields sent to managed AI (health info mapping).
- [ ] Confirm backend retention and backup settings.
- [ ] Confirm the web deletion page works end-to-end (test with Play review in mind).
- [ ] Declare user-generated content in the content rating and re-check the Data safety form for community posts (photos, name, user IDs).
- [ ] Confirm the in-app report action exists and works offline-tolerant (error shown).
- [ ] Confirm the app builds do not include Firebase/Crashlytics/analytics (currently none in pubspec.yaml).
- [ ] Confirm that the internal test track matches this declaration before moving to production.
