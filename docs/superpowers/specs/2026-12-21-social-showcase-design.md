# Friends, sharing and the public showcase: design

Status: design for review, 2026-12-21. Nothing in here is built yet.
Scope: PlatePal Tracker (app and `ai_backend/`), the website `plate-pal.de`, and a small bridge in PlatePal.
Legal input: the German/EU checklist of 2026-12-21 (research, not legal advice). Its requirements are designed in and marked **[L]**.

Reading order for the builder: sections 1 to 4 for the why, section 5 for what to build, section 6 for the order, section 8 for what is still open.

---

## 1. Intent and why

PlatePal Tracker is a private, offline-first food diary. PlatePal is a social app for eating together. Today they share one thin bridge: an optional account link and a "From PlatePal" inbox.

This feature set adds a social layer that connects both apps and gives them a public face:

1. **Friends in the Tracker.** Add friends, see each other's streak, share dishes with them.
2. **A public showcase at `plate-pal.de/recipes`.** A "food Instagram" of dishes people made in the Tracker or ate together in PlatePal. Every post can be pulled into the Tracker with all ingredients prefilled, or turned into a PlatePal invitation.
3. **Search.** The Tracker's search bar also finds showcase dishes and ingredients and friends' dishes.

Why it matters to the operator: the app should feel alive and worth showing to others, while staying legally safe for a private operator in Germany. A public feed of user content is the riskiest thing the project has done so far (pranks, illegal content, health data, image rights, platform duties). The design therefore treats moderation, privacy and erasure as first-class parts, not add-ons.

## 2. Goals, non-goals and anti-goals

### Goals

- G1. Tracker accounts can opt into a community profile, add friends, block people and share their streak with friends.
- G2. A dish can be shared as a post: with friends only, or with everyone.
- G3. Posts for everyone are pre-screened by a self-hosted LLM and published only after the admin approves them.
- G4. `plate-pal.de/recipes` shows approved posts from both apps, with rich link previews and good SEO.
- G5. Every public post has two actions: "Eat this together in PlatePal" and "Track in PlatePal Tracker".
- G6. Importing a post opens an editor with every ingredient prefilled. The user changes amounts, deletes or adds ingredients, and the nutrition recalculates.
- G7. The Tracker search finds showcase dishes, showcase ingredients and friends' dishes.
- G8. PlatePal users can post to the showcase and bring their PlatePal friends over through the existing account link.
- G9. Report, block, takedown, statement of reasons, complaint, export and erasure all work end to end, including the website.
- G10. The old recipe wiki (site views and `recipe-backend`) is gone.

### Non-goals (this version)

- Comments, direct messages, group chats, stories, video, reposts.
- Likes and follower counts. The feed is chronological, with no ranking by engagement.
- Avatar or profile photo upload. Avatars are presets.
- More than one photo per post.
- Editing a post after it was submitted. Withdraw and post again.
- Public author pages and public streaks.
- iOS universal links. Android only, as today.
- A CDN, object storage or a second database server.
- Feeding showcase content into the AI chat.
- Automatic face detection or automatic image classification that decides anything.
- Real-time updates and push notifications. The app pulls.

### Anti-goals (must never happen)

- A1. **A prank or illegal post becomes public without a human decision.** No code path publishes without an admin approval event. LLM down means the post waits.
- A2. **An account becomes necessary.** The diary, local dishes, Open Food Facts search and import stay fully usable without login and offline.
- A3. **Health data leaks.** Diary entries, calorie goals, weight, Health Connect data and "what I ate when" never leave the device through this feature. A post carries a recipe, not a diary.
- A4. **Silent network traffic.** Until the user turns the community on, the app sends nothing to the social or showcase endpoints.
- A5. **The LLM is steered by post text** into approving, or its output is shown or executed anywhere unescaped.
- A6. **Erased content stays visible** on the site, in the API or in caches beyond the stated period.
- A7. **People are discoverable by e-mail address** or can be enumerated.

## 3. Constraints

- **Backend.** `ai_backend/` is a stdlib Python 3.12 HTTP server with SQLite (WAL), one process, at most 32 concurrent connections, on a VPS in Frankfurt. The only non-stdlib dependency is `python3-cryptography`. It already has accounts, sessions, e-mail verification, persisted throttles, AES-256-GCM storage helpers, export, purge, retention, a mailer and a tested deploy script. Schema changes are additive and applied at start-up.
- **App.** Flutter, sqflite, provider, go_router, l10n in de, en, es. Four tabs. No analytics. Open Food Facts is the only third-party lookup.
- **Website.** Vue 3, Vite, Tailwind v4, vue-i18n with en, de, cs, jp (no es). The CSP is a meta tag in `index.html`. It is a client-rendered SPA, deployed from `main` by a timer. The deploy user has no passwordless `sudo`, so web server config and systemd changes need the operator.
- **PlatePal.** Firebase (Firestore, RTDB, Storage, Functions in `europe-west1`). The functions live in a private repository; this repo carries them as patches in `tool/security/functions/`. Friends are mutual entries in `Users/{uid}.Friends`, changed only by `functions/friend_requests.js`. The link to the Tracker stores an HMAC of the Firebase uid on the Tracker side (`platepal_links.pf_sub`) and signs short-lived Ed25519 tokens for actions.
- **Moderation model.** A self-hosted model behind `ai.plate-pal.de`, running on the operator's machine at home. It can be offline for hours or days.
- **One admin.** One person reviews everything, mostly on a phone.
- **Legal.** German and EU law for a private, non-commercial operator: DSA, GDPR, DDG, TDDDG, KUG, UrhG, plus Google Play's UGC and account deletion policies. The checklist says to plan for the **full** DSA platform duties and not rely on the small-enterprise exemption. **[L]**
- **Promises already made.** The privacy policy says data stays on the device unless the user opts in, the server is in Germany, and the app has no tracking. The design must not break those sentences.

Facts found during recon that shape the design:

- The wiki database on the VPS holds **0 recipes and 0 ingredients** (checked read-only on 2026-12-21). Removing the wiki loses no content.
- The Tracker app still has an "import from wiki link" path (`lib/screens/settings/import_data_screen.dart`, `/wiki-api/recipes/{slug}/export`). With zero recipes it can only return 404 today.
- The dish form already recalculates totals from ingredients: `nutrition × nutritionMultiplier(amount, unit)`, where an ingredient's `nutrition` is per 100 g or ml, or per piece for counted units (`lib/utils/unit_conversion.dart`).
- The form already takes an imported draft (`DishCreateScreenAdvanced(importedDraft:)`), today with ingredient names only.
- The existing deep link contract `platepal://create-plate?d=` (v1: name, description, ingredient names) is live in the released PlatePal app. The showcase can use it without a PlatePal release.
- Dish sharing by e-mail address exists (`dish_shares`). It predates friends and is keyed by e-mail.
- `plate-pal.de` has no `/.well-known/assetlinks.json` yet. PlatePal's verified links live on `plate-pal-dfecc.web.app`.

## 4. Approaches

### 4.1 Where posts, images and moderation live

| | A. Extend `ai_backend` | B. New service | C. Firebase (PlatePal project) |
|---|---|---|---|
| Accounts, sessions, verification | already there | must call back or share the database | Tracker users have no Firebase account |
| Export, erasure, retention | extend the existing functions | a second place to keep in step | a third place, with a US processor |
| Images | new: Pillow and files on disk | same | Storage and CDN exist |
| Privacy text | "our server in Germany" stays true | stays true | breaks the Tracker's promise |
| Ops | one unit, one backup, one deploy script | two of each | none on the VPS, more on Firebase |
| Risk | public read traffic shares a process with the AI proxy | cross-service auth bugs | health-adjacent data in a second ecosystem |

**Recommendation: A.** The hard parts (identity, throttles, erasure, tested deploys) exist and are the parts that go wrong when duplicated. The shared-process risk is handled by caching public reads at the web server and by small, bounded handlers. To keep `server.py` (2,856 lines) from growing, the new code lives in mixin modules like `platepal_link.py` does: `social.py`, `showcase.py`, `moderation.py`, `media.py`, `admin.py`. The handler gets a small route table instead of more `if path ==` chains.

Rejected: B buys isolation the project does not need at this size and doubles the erasure surface. C contradicts decision "B" from the brief and the privacy policy.

New dependency: `python3-pil` (Ubuntu package), the same way `python3-cryptography` is used. It is needed because the server must decode and re-encode every image itself; trusting the client to strip metadata is not acceptable.

### 4.2 How PlatePal posts get into the showcase

| | A. Signed push through the account link | B. Shadow authors without a Tracker account | C. Showcase pulls from Firestore |
|---|---|---|---|
| Who can post | PlatePal users with a linked Tracker account | every PlatePal user | every PlatePal user |
| Identity | one: the Tracker profile | two classes of author | Firebase uid on the VPS |
| Terms, statement of reasons, complaints | Tracker account and e-mail | must be rebuilt inside PlatePal | must be rebuilt inside PlatePal |
| Erasure | Tracker purge, plus unlink | new signed "erase" action and trust in it | sync job |
| New trust | one more token action (`act=post`) | same, plus display names from tokens | Firebase service account on the VPS |
| Work in the private functions repo | small | medium | medium, plus rules |

**Recommendation: A.** The link, the token format, replay protection and the pseudonymous `sub` exist. A post from PlatePal is then an ordinary post with `origin = platepal`, owned by a Tracker account, and every legal flow works unchanged. The cost is friction: a PlatePal user needs a Tracker account and the link. That is an open question (section 8, Q5); B can be added later without changing the data model, because posts already carry an origin.

C is rejected: plates are events with places, times and guests. A server that can read them is a leak waiting to happen.

### 4.3 How the website reads posts

| | A. SPA calls a public read API | B. Static prerender at build | C. SPA plus server-rendered head |
|---|---|---|---|
| Link previews (WhatsApp, Telegram, Signal) | none: those crawlers run no JavaScript | yes | yes |
| Search engines | works for Google, weak elsewhere | best | good, with JSON-LD |
| Freshness after approve or erase | immediate | needs a rebuild per change; the deploy is git-driven | immediate |
| Moving parts | none | a build trigger from the backend into the site repo | one web server location |

**Recommendation: C.** A food feed lives on shared links, so previews are not optional, and erasure must not wait for a build. The backend serves `/recipes/p/<id>` as the site's own `index.html` with the post's title, description, Open Graph tags, canonical link and JSON-LD injected into `<head>`. The SPA then boots as usual. The feed itself, `/recipes`, stays a plain SPA page calling the API.

This needs one web server location (operator, one time). If that is not wanted, the fallback is a share host on the backend (`https://tracker.plate-pal.de/p/<id>` with the tags and a redirect), which needs no server config but gives uglier links. See Q4.

---

## 5. The chosen design

### 5.1 Overview

```
 Tracker app ──┐                             ┌── plate-pal.de/recipes  (SPA, public)
               │   https://tracker.plate-pal.de/v1
 PlatePal app ─┼──► ai_backend ─────────────┼── plate-pal.de/recipes/p/<id> (head injected)
  (via signed  │    social.py   profiles, friends, blocks, streak
   function    │    showcase.py posts, feed, search, public pages
   tokens)     │    media.py    image pipeline, files in data/media
               │    moderation.py  queue worker ──► self-hosted LLM (OpenAI-compatible)
               │    admin.py    admin login (password + TOTP), decisions, log
               └──────────────────────────── plate-pal.de/recipes/admin (SPA, admin only)
```

Two opt-in levels in the app, both off by default:

1. **Browse** (no account): the user turns on "Community". The app may now read the public showcase.
2. **Join** (account): the user creates a community profile. This needs a verified e-mail, the 16+ confirmation and acceptance of the community rules. Only then do friends, posting and streak sharing exist.

### 5.2 Data model

All tables are added by `CREATE TABLE IF NOT EXISTS` at start-up. Every `user_id` references `users(id) ON DELETE CASCADE` unless noted. Times are ISO strings in UTC like the rest of the schema.

**`social_profiles`**

| Column | Notes |
|---|---|
| `user_id` PK | |
| `handle` UNIQUE | 3 to 20 chars, `[a-z0-9_]`, starts with a letter, reserved words refused (`admin`, `platepal`, `tilli`, `support`, ...). Can change once per 30 days. |
| `display_name` | 1 to 30 chars, same forbidden-character rule as `platepal_link._forbidden` |
| `avatar` | id of a preset (`tilli-1` ... ), no upload |
| `rules_version`, `rules_accepted_at` | community rules acceptance **[L]** |
| `age_confirmed_at` | "I am 16 or older", required, no parental route **[L]** |
| `streak_visibility` | `off` (default) or `friends` **[L]** |
| `platepal_suggestions` | 0 (default) or 1: may be suggested to linked PlatePal friends |
| `handle_lookup` | 1 (default) or 0: can be found by exact handle |
| `suspended_until`, `suspension_reason` | posting to everyone suspended; set only by an admin decision |
| `created_at`, `handle_changed_at` | |

**`friendships`**: `user_a`, `user_b` (always `user_a < user_b`), `created_at`, `source` (`request`, `invite`, `platepal`). PK `(user_a, user_b)`.

**`friend_requests`**: `from_user`, `to_user`, `created_at`. PK `(from_user, to_user)`. Declining deletes the row and tells the sender nothing.

**`friend_invites`**: `code_hash` PK (keyed hash, like e-mail tokens), `user_id`, `created_at`, `expires_at` (7 days), `uses_left` (10). One active invite per user.

**`blocks`**: `blocker`, `blocked`, `created_at`. PK `(blocker, blocked)`.

**`friend_suggestions`**: `user_id`, `suggested_user_id`, `created_at`, `expires_at` (30 days). Written only by the PlatePal friends import.

**`streak_snapshots`**: `user_id` PK, `days`, `logged_today`, `local_day` (`YYYY-MM-DD`), `updated_at`. Deleted when `streak_visibility` goes back to `off`.

**`posts`**

| Column | Notes |
|---|---|
| `id` PK | 12 random URL-safe chars. Also the public URL id. |
| `author_id` | |
| `origin` | `tracker` or `platepal` |
| `audience` | `friends` or `everyone` |
| `status` | see 5.4 |
| `scan` | `none`, `queued`, `clear`, `flagged`, `held`, `unavailable` |
| `friends_visible` | 1 or 0. Set to 0 by an "everywhere" removal. |
| `payload` | post JSON v1 (below). Stored with `_encrypt_text` (AAD `post:<id>`) while not published to everyone; stored as plain JSON once `status = published`, because it is public then and feeds search. |
| `content_hash` | SHA-256 of the canonical payload plus media hash. A decision must name it. |
| `title`, `lang` | denormalised, filled only when published to everyone |
| `media_id` | nullable for friends posts, required for everyone |
| `dish_ref` | the author's local dish id, optional, never shown to others |
| `created_at`, `submitted_at`, `published_at`, `closed_at` | |
| `imports` | counter, see 5.12 |

**Post payload v1** (what other people get):

```json
{
  "v": 1,
  "title": "Linsen-Dal mit Reis",
  "caption": "Schnell, günstig, sättigend.",
  "lang": "de",
  "servings": 2,
  "category": "dinner",
  "ingredients": [
    {"name": "Rote Linsen", "amount": 160, "unit": "g",
     "nutrition": {"calories": 353, "protein": 24, "carbs": 50, "fat": 2, "fiber": 11, "sugar": 2, "sodium": 0.01},
     "barcode": null}
  ],
  "nutrition": {"calories": 1130, "protein": 52, "carbs": 190, "fat": 14, "fiber": 26, "sugar": 9, "sodium": 1.2}
}
```

- Field names and meaning match `Dish.toJson` and `Ingredient.toJson`: `nutrition` on the dish is the whole recipe, on an ingredient it is per 100 g or ml (per piece for counted units).
- `nutrition` (both levels) is present only when the author switched "Include nutrition values" on for this post. **[L]**
- Limits: title 80, caption 600, 50 ingredients, ingredient name 100, servings 0.5 to 100, payload at most 32 KiB. Numbers must be finite and not negative; per-100 energy at most 900 kcal; recipe energy at most 20,000 kcal. Text passes the existing forbidden-character check. URLs, e-mail addresses and phone numbers in title or caption are refused at submission as a validation error.
- Never in a post: ids of the author's diary, logged times, meal types, goals, weight, the author's e-mail, the PlatePal plate's place, time or guests.

**`post_media`**: `id` PK (22 random URL-safe chars), `owner_id`, `post_id` (nullable until attached), `sha256`, `width`, `height`, `bytes`, `colour` (average colour for placeholders), `encrypted` (1 for friends-only), `created_at`.

**`moderation_events`** (append-only, never updated): `id`, `post_id` (no FK, survives post deletion), `author_id` (set to NULL on account erasure), `actor` (`author`, `system`, `llm`, `admin`), `admin_id`, `action` (`submitted`, `scan_result`, `approved`, `rejected`, `removed`, `restored`, `withdrawn`, `suspended`, `unsuspended`, `complaint_filed`, `complaint_decided`, `notice_filed`, `notice_decided`), `scope` (`showcase`, `everywhere`), `reason_code`, `note`, `automated_detection` (0/1), `model`, `content_hash`, `created_at`.

**`statements`** (DSA Art. 17 record **[L]**): `id`, `event_id`, `user_id`, `post_id`, `restriction` (`not_published`, `removed`, `removed_everywhere`, `posting_suspended`), `ground` (`terms` or `law`), `clause`, `facts`, `automated_detection`, `automated_decision` (always 0), `redress_until`, `sent_at`, `locale`.

**`notices`** (DSA Art. 16 **[L]**): `id`, `target_type` (`post`, `profile`), `target_id`, `reporter_user_id` (nullable), `reporter_email` (nullable, encrypted), `reporter_name` (nullable, encrypted), `category`, `explanation` (up to 2,000 chars), `good_faith` (1), `snapshot` (encrypted copy of the reported content at report time), `status` (`open`, `actioned`, `dismissed`), `created_at`, `decided_at`, `decision_event_id`, `complaint_token_hash`.

**`complaints`** (DSA Art. 20 **[L]**): `id`, `kind` (`author`, `reporter`), `event_id`, `user_id` (nullable), `text` (up to 2,000), `status` (`open`, `upheld`, `reversed`), `created_at`, `decided_at`, `admin_id`, `answer`.

**`admin_accounts`**: `user_id` PK, `totp_secret` (encrypted), `totp_confirmed_at`, `created_at`. **`admin_recovery_codes`**: `user_id`, `code_hash`, `used_at`. **`admin_sessions`**: `token_hash` PK, `user_id`, `created_at`, `last_seen_at`, `ip_hash`.

**Search**: an FTS5 table `showcase_fts(title, caption, ingredients, post_id UNINDEXED, lang UNINDEXED)` and `showcase_ingredients(name_norm, lang, name, unit, nutrition, uses)`. Both hold only posts that are published to everyone and are rebuilt for a post on approve, remove and withdraw. (FTS5 is available in the Python build used here; the builder confirms it on the VPS and falls back to `LIKE` if not.)

**`showcase_visits`**: `month`, `visitor_key`. A keyed hash of the bucketed IP with a key that changes each month, used only to count monthly active recipients (DSA Art. 24(2)). Rows of a closed month collapse into one count in `showcase_stats(month, recipients)`.

### 5.3 API

Base `https://tracker.plate-pal.de/v1`. "Bearer" is the existing `pptr_` session. "Profile" means bearer plus an existing, non-deleted community profile. "Public" means no auth. Errors use the existing `APIError` shape with `platepal_*` codes.

**Community profile and friends** (`social.py`)

| Method and path | Auth | Purpose |
|---|---|---|
| `GET /social/me` | Bearer | profile, counts, suspension state, or `{"joined": false}` |
| `PUT /social/profile` | Bearer, verified e-mail | create or update. Creation requires `rules_version`, `age_16: true` |
| `DELETE /social/profile` | Bearer | leave the community: deletes profile, friendships, requests, blocks, streak, posts and media; the account stays |
| `GET /social/users/<handle>` | Profile | exact lookup. 404 when unknown, blocked either way or `handle_lookup = 0` (one answer for all, no enumeration) |
| `GET /social/friends` | Profile | friends (with streak where shared), incoming, outgoing, suggestions |
| `POST /social/friends/request` | Profile | `{handle}` or `{invite}`. If the other side already asked, this accepts |
| `POST /social/friends/respond` | Profile | `{handle, accept}` |
| `DELETE /social/friends/<handle>` | Profile | unfriend, or cancel an outgoing request |
| `POST /social/invite`, `DELETE /social/invite` | Profile | create (replaces the old one) or revoke the invite code |
| `GET /social/invite/<code>` | Public, throttled | display name and avatar for the landing page; nothing else |
| `GET /social/blocks`, `POST /social/blocks`, `DELETE /social/blocks/<handle>` | Profile | block list. Blocking removes the friendship and pending requests both ways |
| `PUT /social/streak` | Profile, `streak_visibility = friends` | `{days, logged_today, local_day}`; refused with 409 while sharing is off |
| `POST /social/platepal/friends` | signed token `act=friends` | PlatePal friends import (5.7) |

**Media** (`media.py`)

| Method and path | Auth | Purpose |
|---|---|---|
| `POST /social/media` | Profile | raw image body (`image/jpeg`, `image/png`, `image/webp`), returns `{id, width, height}` |
| `GET /media/<id>/<variant>` | Public for posts published to everyone; otherwise Bearer and the same check as reading the post | `variant` is `card`, `full` or `og` |

**Posts** (`showcase.py`)

| Method and path | Auth | Purpose |
|---|---|---|
| `POST /social/posts` | Profile | `{audience, payload, media_id, include_nutrition, rights_confirmed, dish_ref}` |
| `GET /social/posts/mine` | Profile | own posts with status, statement of reasons and complaint state |
| `GET /social/posts/<id>` | Bearer | author, a friend (while `friends_visible`), or anyone once published |
| `DELETE /social/posts/<id>` | Profile, author | withdraw and delete, any status |
| `POST /social/posts/<id>/audience` | Profile, author | `friends → everyone` submits for review; `everyone → friends` leaves the showcase |
| `POST /social/posts/<id>/complaint` | Profile, author | internal complaint against a decision, within 6 months |
| `GET /social/feed?cursor=` | Profile | friends' posts, newest first, 20 per page |
| `POST /social/posts/platepal` | signed token `act=post` | post from PlatePal (5.8) |

**Public showcase** (`showcase.py`)

| Method and path | Auth | Purpose |
|---|---|---|
| `GET /showcase/posts?cursor=&lang=&origin=` | Public | published posts, newest first, 24 per page |
| `GET /showcase/posts/<id>` | Public | one post. `410 Gone` after removal or withdrawal, `404` if it never existed or was never public |
| `GET /showcase/search?q=&type=dish\|ingredient&lang=` | Public | FTS search, at most 20 results |
| `POST /showcase/posts/<id>/imported` | Public, throttled | import counter |
| `GET /showcase/page/<id>` | Public | HTML: the site's `index.html` with injected head (5.14) |
| `GET /showcase/sitemap.xml` | Public | published post URLs with `lastmod` |
| `GET /showcase/transparency` | Public | counts for the transparency page |
| `POST /reports` | Public or Bearer | notice (5.5) |
| `POST /complaints` | token from the decision mail | a reporter's complaint |

**Admin** (`admin.py`), all under `/admin`, bearer is a separate `ppad_` admin session

| Method and path | Purpose |
|---|---|
| `POST /admin/login`, `POST /admin/logout` | e-mail, password, TOTP or recovery code |
| `GET /admin/queue?lane=` | posts in review: `review`, `held`, `unscreened` |
| `GET /admin/posts/<id>` | full content, image, scan result, history |
| `POST /admin/posts/<id>/decision` | `{action, scope, reason_code, facts, content_hash}` |
| `GET /admin/notices`, `POST /admin/notices/<id>/decision` | notices |
| `GET /admin/complaints`, `POST /admin/complaints/<id>/decision` | complaints |
| `POST /admin/users/<handle>/suspension` | suspend or lift, with reason |
| `GET /admin/log?cursor=`, `GET /admin/stats` | decision log, counts |

CORS: the origins `https://plate-pal.de` and `https://www.plate-pal.de` are allowed for `/v1/showcase/*`, `/v1/reports`, `/v1/complaints`, `/v1/social/invite/*` and `/v1/admin/*`, extending the existing `PUBLIC_FORM_PATHS` idea to prefixes. No cookies are used anywhere, so there is no CSRF surface. Everything else keeps today's policy.

Caching: public showcase JSON answers with `Cache-Control: public, max-age=60`. Admin and bearer answers are `no-store`.

### 5.4 Post lifecycle

```
                        ┌───────────── friends audience ─────────────┐
 compose ──► POST ──────┤                                            ├──► status = live_friends
 (in app)               └─ everyone audience ─► status = in_review ──┘      (friends see it at once)
                                   │  scan = queued
                                   ▼
                        deterministic checks + LLM pre-screen
                         scan = clear | flagged | held | unavailable
                                   │
                                   ▼
                              admin decision  (always, for every post)
                 ┌─────────────────┼──────────────────────┐
              approve          reject (showcase)      reject (everywhere)
                 │                  │                       │
        status = published   status = rejected      status = rejected
        public on the site   friends still see it   friends_visible = 0
                 │
        later: notice or own review ──► removed (showcase | everywhere) ──► complaint ──► restored
        any time: author withdraws ──► withdrawn (deleted)
```

Statuses: `live_friends`, `in_review`, `published`, `rejected`, `removed`, `withdrawn`.

Rules:

1. **Friends posts are not pre-moderated.** They go to people the author accepted, which is not dissemination to the public. **[L]** The admin cannot read them. Report and block exist on every post; a report carries a copy to the admin (5.5).
2. **A post for everyone is a friends post plus a request to publish.** Friends see it immediately. This keeps one content model and makes "not suitable for the showcase" different from "must disappear".
3. **Submission is immutable.** The payload and image are frozen at submit and hashed. The admin's decision names the hash; a mismatch is a 409. What the admin saw is what goes public.
4. **Only `approved` by an admin moves a post to `published`.** The function that sets `status = published` takes an admin session and writes the event in the same transaction. There is no other caller. A test walks every endpoint and asserts this (5.16).
5. **The LLM labels, a human decides.** **[L]** `held` is the label for "obvious prank or violation". Held posts sit in their own collapsed lane so they do not push real posts down, and they are never public, which is the "block" the brief asks for. Each still needs one tap from the admin to reject, with the reason prefilled. This keeps every decision a human one (outside GDPR Art. 22).
6. **LLM unavailable.** The worker retries after 1, 5 and 15 minutes, then hourly for 24 hours, then sets `scan = unavailable`. The post is in the admin queue from the moment it is submitted, in the "not pre-screened" lane, and can be decided at any time. It never times out into publication.
7. **The admin's own posts** skip the wait for the scan but still need the explicit approve tap in the queue, so the log has no special case.
8. **Who may submit for everyone** is a server setting, `PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS = admin | all`, default `admin`. With `admin`, the app shows only "Friends" as an audience to everyone else. This matches "by default only I publish" and lets the operator open it up without a release (Q1).
9. **Reject and remove produce a statement of reasons** (5.5) by e-mail and in "My posts".
10. **Rejected and removed content is kept hidden for 6 months** so a complaint can be handled, then deleted. If the author deletes the post or the account, the content goes at once and only the content-free event row stays.

Reason codes (fixed list, each with de/en/es text for the author): `prank_or_nonsense`, `not_food`, `spam_or_ads`, `people_in_photo`, `not_own_photo`, `misleading_nutrition`, `dangerous_advice`, `hate_or_harassment`, `sexual_content`, `illegal_content`, `personal_data`, `duplicate`, `other` (free text required).

### 5.5 Moderation, notices and complaints (DSA) **[L]**

**Notice and action (Art. 16).** One endpoint, two entry points: "Report" on every post and profile in the app, and a form at `plate-pal.de/recipes/report?post=<id>` linked from every public post and from the footer. Fields: category (same list as the reason codes, plus "illegal content" with a free-text legal reason), explanation, the exact URL or post id (prefilled), name and e-mail (required on the web form except for the category covering child sexual abuse material, optional in the app where the account identifies the reporter), and a confirmation that the notice is made in good faith. The reporter gets a confirmation of receipt by e-mail without delay and, after the decision, the decision with the redress options. Notices are decided by the admin. Target time: 48 hours; illegal-content categories are sorted first and trigger an immediate e-mail to the admin.

For a friends post the server stores an encrypted snapshot of the post with the notice. That is the only way the admin ever sees friends content, and the privacy policy says so.

**Statement of reasons (Art. 17).** Created for every reject, removal and suspension. Contents: what was restricted and where (showcase only, or everywhere), the facts, whether automated means were used to detect it (yes when the LLM or a deterministic check flagged it) and to decide it (always no), the ground (the clause of the community rules, or the law for illegal content), and the redress options: internal complaint within 6 months, out-of-court dispute settlement, court. Sent by e-mail in the account's language and shown in "My posts". The record is structured so it can be entered into the Commission's transparency database if that duty applies (Q6).

**Complaints (Art. 20).** Authors complain from "My posts", reporters through a single-use link in their decision mail. Free of charge, open for 6 months after the decision, decided by the admin "not solely by automated means", answered with reasons. Upholding or reversing writes an event; reversing restores the post.

**Misuse (Art. 23).** After a prior warning, the admin can suspend an account from posting to everyone for a stated period when it repeatedly posts manifestly illegal content, and can stop processing notices from a reporter who repeatedly files manifestly unfounded ones. Both are manual decisions with a statement of reasons. The rule and the criteria are in the community rules.

**Terms (Art. 14).** The community rules at `plate-pal.de/recipes/rules` (and in the app) state what is not allowed, how moderation works (pre-screening by a self-hosted model, human decision), and the complaint path, in plain language.

**Recommender transparency (Art. 27).** The public feed and the friends feed are newest first. Search results are ordered by text match, then date. Nothing is personalised. One paragraph in the rules says so.

**Minors (Art. 28) and dark patterns (Art. 25).** The community is 16+. No profiling, no ads. Opt-ins are unticked, "No" is as easy as "Yes", leaving the community is one screen away from joining it.

**Transparency reporting (Art. 15, 24).** `tools/transparency_report.py` counts from `moderation_events`, `notices`, `complaints`: notices by category, median handling time, decisions by reason, own-initiative actions, complaints and their outcome, suspensions, use of automated means with a description and an error indicator (share of `held` posts the admin approved, share of `clear` posts the admin rejected). The page `plate-pal.de/recipes/transparency` shows the last report and the average monthly active recipients.

**Contact points (Art. 11, 12).** The Impressum already names the contact address; the rules page names it as the single point of contact for authorities and users, with German and English as languages.

**Suspected serious crimes (Art. 18).** The admin runbook says: remove, do not delete the evidence, inform the police.

**The decision log.** Every row of `moderation_events` is written in the same transaction as the state change it describes. The table has no update or delete path in code except the retention job and the erasure job (which only clears `author_id`).

### 5.6 Admin moderation UI and its auth

**Where.** `plate-pal.de/recipes/admin`, part of the SPA, `noindex`, not linked from the navigation. Built for a phone first.

**Who.** The admin is a Tracker account that has a row in `admin_accounts`. The row is created only from the server shell: `python3 tools/admin.py enroll --email <address>` prints the `otpauth://` URI as text and ten single-use recovery codes, once. There is no web path to become an admin. The address is not written in code, config in the repository, or this document.

**Login.** E-mail, password (the account's existing scrypt hash) and a TOTP code (RFC 6238, SHA-1, 30 s, ±1 step, implemented with `hmac`; a used code cannot be reused within its window) or a recovery code. On success the server issues a `ppad_` token: 30 minutes idle, 12 hours at most, one active session, stored hashed. The SPA keeps it in memory (a reload means logging in again; `sessionStorage` is acceptable if that proves too annoying). Failed logins are throttled per IP and per account with the existing persisted throttles, 5 per 15 minutes, and each failure and success mails the admin.

**What is kept from the old wiki.** No code. Three ideas carry over, rebuilt on the Tracker backend: password plus TOTP with single-use recovery codes, lockout on failed attempts, and re-encoding every uploaded image on the server. The Argon2 and JWT machinery, the refresh cookie, the rich-text editor and the multi-locale content model are dropped.

**Screens.** Queue (three lanes), post detail, notices, complaints, log, stats. Sketch in 5.18. The decision buttons are disabled until the image has loaded and the ingredient list has been scrolled into view once, a small guard against approving on the title alone.

**Admin notifications.** One e-mail when the queue goes from empty to non-empty, then at most one digest per hour. Notices in an illegal-content category mail immediately.

### 5.7 Friends

**Becoming friends**

- By **handle**: exact match only, no directory, no suggestions from the address book, no search by e-mail (anti-goal A7).
- By **invite link or QR**: `https://plate-pal.de/go/friend/<code>`. Opening it in the app shows the inviter's name and "Send friend request". The link is a request shortcut, not an auto-accept: the inviter still confirms. (An invite code that auto-accepts would let a leaked link add strangers.)
- By **PlatePal import**: suggestions, see below.

A request is pending until accepted, declined (silently) or cancelled. Limits: 500 friends, 50 pending outgoing requests, 20 new requests per day.

**Block** is separate from report. **[L]** It removes the friendship and pending requests in both directions, hides each side's posts and profile from the other (lookups answer 404), and stops new requests. The blocked person is not told. Blocking is available on any profile or post, including public ones: public posts of a blocked author are hidden in that user's app. The list is in the community settings.

**What friends see:** handle, display name, avatar, friends-audience posts, and the streak if shared. Nothing else. Not the e-mail, not the diary, not online status.

**PlatePal friends import (M4).** Both apps stay in charge of their own friendships; the Tracker only gets suggestions.

1. In the Tracker: "Find my PlatePal friends" (only shown when the accounts are linked). The Tracker opens `platepal://tracker-friends`.
2. PlatePal shows what will happen and asks for confirmation.
3. PlatePal calls the callable `mintTrackerAction` with `act: "friends"`. The function reads the caller's mutual friends, computes for each the same HMAC it uses as `sub`, and posts `{token, friends: [<64 hex>...]}` to `POST /v1/social/platepal/friends`. The token commits to the hash of the list, like `act=push` commits to the item hash. At most 500 entries.
4. The Tracker backend looks each value up in `platepal_links.pf_sub`. A match becomes a row in `friend_suggestions` only if **both** sides have a community profile with `platepal_suggestions = 1`, are not friends and have not blocked each other. Values without a match are discarded in memory and never stored or logged.
5. The Tracker shows "People you know from PlatePal" with "Add" per person and "Add all". Each add is a normal friend request.

A suggestion shows the Tracker display name and handle. It does not say which PlatePal friend it is. `platepal_suggestions` is off by default and described as "Let my PlatePal friends find me here".

This is a one-shot import the user can repeat, not a continuous sync. Unfriending in one app changes nothing in the other.

The existing e-mail based dish sharing stays as it is (Q9).

### 5.8 PlatePal posts in the showcase (M4)

On a past plate the host or a guest sees "Post to the showcase" (only when linked; otherwise the existing "Connect" row).

1. PlatePal shows a composer prefilled from the plate: title, description, ingredient names, the plate photo. The user can edit the text and must confirm the rights and people-in-photo statement.
2. PlatePal uploads the photo's bytes to `POST /v1/social/media` with a signed token `act=media` in the `Authorization` header (scheme `PlatePal`), committing to the SHA-256 of the body.
3. PlatePal calls `mintTrackerAction` with `act: "post"`; the function posts `{token, item}` to `POST /v1/social/posts/platepal`, the token committing to the item hash. The item is: title, caption, ingredient names, `media_id`, `lang`, `audience`, `ref` (plate id, for de-duplication), `rights_confirmed`.
4. The backend resolves `sub` to the linked Tracker account, requires a community profile there, and creates an ordinary post with `origin = platepal`.

What never crosses: place, area, time, guests, ratings, diet verification, the host's name. Ingredients arrive as names without amounts and there is no nutrition, because PlatePal has none. The card says so ("No amounts yet") and the import editor asks the user to fill them in, exactly as the existing "From PlatePal" import does.

If the link is removed from the PlatePal side (including PlatePal account deletion), posts with `origin = platepal` are withdrawn. That makes PlatePal's erasure reach the showcase.

Functions work: one patch (`0008`) in `tool/security/functions/` adding the three actions `friends`, `media`, `post` to `mintTrackerAction`, with the existing key and per-user rate limits.

### 5.9 Streak visibility

- The streak stays computed on the device (`computeStreak`). The server never sees logged days.
- Default: **not shared.** **[L]** The switch "Share my streak with friends" is in the community profile, unticked. Turning it on shows what is sent: the number of days in the current run and whether something was logged today. Nothing about what or how much.
- When on, the app uploads `{days, logged_today, local_day}` after a log and at most once per hour. Turning it off deletes the snapshot on the server.
- Friends see "12 days" with the existing streak chip, or nothing when the snapshot is older than 48 hours (no "lost their streak" signal: the Tracker's streak is deliberately pressure-free, and that tone carries over. No rankings, no leaderboards, no nudges about a friend's streak).
- Streaks are not public and not on the website.
- Legal basis: consent, withdrawn by the same switch.

### 5.10 In-app screens

**Entry points.** A "Community" row in the menu, always visible. After the user turns the community on, a fifth tab appears: Meals, Calendar, Chat, **Community**, Menu. Before that the app makes no request to the social or showcase endpoints (A4).

**First open (intro).** Tilli in the share pose, three short lines: browse without an account; join to add friends and share; everything here is optional. Two buttons: "Browse" and "Not now". A link to the community rules and the privacy section.

**Community tab.** Two segments: "Friends" and "Discover".

```
┌──────────────────────────────────────────┐
│ COMMUNITY //                    👤  ⋯    │
│ ┌──────────┬──────────┐                  │
│ │ FRIENDS  │ DISCOVER │                  │
│ └──────────┴──────────┘                  │
│ ┌──────────────────────────────────────┐ │
│ │ [photo 4:3]                          │ │
│ │                                      │ │
│ ├──────────────────────────────────────┤ │
│ │ Linsen-Dal mit Reis                  │ │
│ │ @mara · 2 h · from Tracker           │ │
│ │ 565 KCAL | P26 | C95 | F7  / serving │ │
│ │ [ + ADD TO MY DISHES ]   [ ⋯ ]       │ │
│ └──────────────────────────────────────┘ │
│ ┌──────────────────────────────────────┐ │
│ │ [photo]                              │ │
│ │ Sonntagsbraten zu sechst             │ │
│ │ @jo · yesterday · from PlatePal      │ │
│ │ No amounts yet                       │ │
│ │ [ + ADD TO MY DISHES ]   [ ⋯ ]       │ │
│ └──────────────────────────────────────┘ │
│  Meals  Calendar  Chat  Community  Menu  │
└──────────────────────────────────────────┘
```

- "Friends" needs a profile; without one it shows the join card. Empty state with Tilli: "No friends yet" and "Add a friend".
- "Discover" is the public showcase and works without an account.
- `⋯` on a card: Eat together in PlatePal, Share link (public posts only), Report, Block @handle.
- Pull to refresh; the last page of each feed is cached locally and shown offline with the existing offline banner.

**Post detail.** Photo, title, author, origin badge, caption, ingredient list with amounts, nutrition per serving and whole recipe (or "The author shared no nutrition values"), a line "Values come from the author and are not checked", then the buttons: "Add to my dishes", "Log now", "Eat together in PlatePal". Report and Block in the overflow menu, each its own labelled entry. **[L]**

**Share sheet.** Opened from a dish ("Share") and from the dish form.

```
┌──────────────────────────────────────────┐
│ SHARE DISH //                         ✕  │
│ [photo]  Linsen-Dal mit Reis             │
│          Change photo                    │
│ Caption                                  │
│ ┌──────────────────────────────────────┐ │
│ │ Schnell, günstig, sättigend.         │ │
│ └──────────────────────────────────────┘ │
│ Who can see it                           │
│ (•) Friends                              │
│ ( ) Everyone · reviewed before it        │
│     appears on plate-pal.de/recipes      │
│ [ ] Include nutrition values             │
│     Of the recipe. Never your diary.     │
│ ▸ What others will see  (preview)        │
│ [ ] This is my own photo and shows no    │
│     people.                (Everyone)    │
│ [            SHARE            ]          │
│ Also: Send to PlatePal · Export file     │
└──────────────────────────────────────────┘
```

- The nutrition box is unticked the first time. The app remembers the last choice per audience on the device. **[L]** (Q3)
- "Everyone" needs a photo and the rights box. It is hidden while the server says submissions are admin-only.
- The first share ever shows the community rules with the licence text and needs "Accept" (version stored in the profile). **[L]**
- The preview renders the card exactly as others get it, built from the same payload that is sent.
- After sharing for everyone: "Sent for review. You'll get an e-mail when it is decided." Status is visible in "My posts".
- The existing "Share to PlatePal" and file export stay, as secondary actions in the same sheet.

**My posts.** List with status chips: With friends, In review, Public, Not published, Removed. A not-published or removed post opens the statement of reasons with "Complain about this decision" and "Delete post". Public and friends posts offer "Stop sharing" and "Delete".

**Friends.** Segments "Friends" and "Requests". Add by handle, "Invite" (link and QR), "Find my PlatePal friends". A friend row shows avatar, name, handle and the streak chip. Row menu: Remove, Block.

**Profile and community settings.** Handle, display name, avatar preset; switches: share my streak with friends, let people find me by handle, let my PlatePal friends find me; blocked people; community rules; "Leave the community" (deletes profile, friends and posts, keeps the account), with a plain confirmation.

**Import editor.** This is the existing dish form opened with a full draft. See 5.11.

### 5.11 Import editor

`PlatePalDishDraft` becomes a general `DishImportDraft` carrying full `Ingredient` objects (name, amount, unit, per-100 nutrition, barcode), servings, the whole-recipe nutrition, the image URL and a source (`platepalLink`, `inbox`, `post:<id>`). `DishCreateScreenAdvanced(importedDraft:)` already loads a draft, marks it dirty, and already offers edit, delete and add for ingredients with `_recalculateNutrition()`.

```
┌──────────────────────────────────────────┐
│ ←  ADD TO MY DISHES //                   │
│ [photo]  Linsen-Dal mit Reis             │
│          by @mara · values not checked   │
│ Servings   [ − ]  2  [ + ]   scale amounts ☑ │
│ ─ INGREDIENTS // ─────────────────────── │
│ Rote Linsen        [ 160 ] g      ✎  🗑  │
│   565 kcal · P38 C80 F3                  │
│ Basmatireis        [ 150 ] g      ✎  🗑  │
│   525 kcal · P11 C117 F1                 │
│ Kokosmilch         [ 100 ] ml     ✎  🗑  │
│   ⚠ no values · tap to add              │
│ [ + ADD INGREDIENT ]                     │
│ ─ NUTRITION // ───────── recalculated ── │
│ 1,130 KCAL  P52  C190  F14  FIBER 26     │
│ 565 kcal per serving                     │
│ [  SAVE  ]      [  SAVE AND LOG  ]       │
└──────────────────────────────────────────┘
```

Behaviour:

1. Every ingredient of the post is a row with its amount in an inline number field. Changing an amount recalculates the totals at once with the existing formula.
2. Delete removes a row; "Add ingredient" opens the existing ingredient modal (search, barcode, manual).
3. The servings stepper with "scale amounts" ticked multiplies every amount by `new / old`. Unticked, it only changes the yield.
4. **Totals rule.** If every ingredient has nutrition, totals are always the sum. If some lack it (PlatePal posts, or the author shared no values), the form starts with the post's totals when it has them, marks the rows without values with the existing "incomplete" state, and shows "Some ingredients have no values. The total may be too low." as soon as the user edits. The existing AI estimate and Open Food Facts lookup stay available per row. The form never silently replaces a known total with a smaller sum.
5. Nothing is saved until the user taps Save. Leaving asks to discard, as today.
6. "Save and log" saves the dish and opens the existing log sheet for it.
7. The saved dish is the user's own copy. A local table `imported_posts(post_id, dish_id, imported_at)` lets a second import offer "Update my copy" or "Add as new". The dish description gets a last line "From @handle on plate-pal.de/recipes" the user can delete.
8. The photo is downloaded into the app's image store like other dish images, so the copy keeps working offline and after the post is gone.
9. After a successful save the app calls the import counter once per post and device.

Importing a public post needs no account.

### 5.12 Search integration

`ProductSearchScreen` today shows local ingredients, local dishes and Open Food Facts products. It gains two sources, each its own titled section and each off until wanted:

| Section | Source | Needs | Where the query goes |
|---|---|---|---|
| My ingredients, My dishes | local database | nothing | stays on the device |
| **Friends** | the locally cached friends feed (last 200 posts, refreshed when the feed loads) | community profile | stays on the device |
| **Community** dishes and ingredients | `GET /showcase/search` | community turned on (browse) | our server |
| Products | Open Food Facts | as today | Open Food Facts |

- Community search starts at 2 characters, debounced 400 ms like the Open Food Facts call, and is cancelled when the text changes. A failure shows nothing but a small "Community search unavailable" line; local and Open Food Facts results are unaffected.
- A community **dish** result opens the post detail, then the import editor. Called from the ingredient picker of the dish form, a community **ingredient** result (name, default unit, per-100 values, "used in N recipes") is added like a local ingredient.
- Ingredients come from `showcase_ingredients`: the distinct ingredients of approved public posts that carry nutrition, merged by normalised name and language, keeping the most frequent values. They are user-provided and labelled "Community, not checked".
- Friends' dishes are searched on the device so the server never sees who searches what among friends, and it works offline.
- Result order in each section: text match, then date. No personalisation.

The import counter (`imports`) is shown on the website card as "Tracked N times" once it is above 4. It is a plain counter with a per-IP throttle, not tied to accounts.

### 5.13 Deep links and app links

**New `https` links on `plate-pal.de`**

| Link | Opens | Purpose |
|---|---|---|
| `https://plate-pal.de/go/track/<postId>` | Tracker | post detail, then import editor |
| `https://plate-pal.de/go/friend/<code>` | Tracker | friend invite |
| `https://plate-pal.de/go/eat/<postId>?d=<payload>` | PlatePal (M4) | plate form prefilled |
| `https://plate-pal.de/recipes/p/<postId>` | browser | the public post page; no app claims it |

The post page stays a web page on purpose: a shared link shows the post with both buttons, and the visitor chooses the app.

**`assetlinks.json`.** New file `platepal-website/public/.well-known/assetlinks.json`, served as a static file at `https://plate-pal.de/.well-known/assetlinks.json` (status 200, no redirect, `application/json`). It lists both packages with `delegate_permission/common.handle_all_urls`:

- `com.platepal.platepaltracker` with the SHA-256 fingerprints of its Play app signing key and its upload key (from the Play Console, Q10).
- `com.lappalis.plate_pal` with the two fingerprints already in PlatePal's `hosting/public/.well-known/assetlinks.json`.

Path scoping is done in each app's manifest, not in this file.

**Tracker manifest.** A second `VIEW` intent filter with `android:autoVerify="true"`, scheme `https`, host `plate-pal.de`, path prefixes `/go/track/` and `/go/friend/`. The custom scheme gets two more hosts as a fallback: `platepaltracker://post/<id>` and `platepaltracker://friend/<code>`. `platePalInitialLocation` and the go_router redirect learn the four forms. Routes: `/community/post/:id` and `/community/invite/:code`.

**PlatePal manifest (M4).** `https`, host `plate-pal.de`, path prefix `/go/eat/`, added to the existing verified filter. The payload `d` is the existing create-plate v1 format with `source: "platepal-showcase"` and an optional `ref` (post id); `tracker_draft.dart` accepts the extra source. A new host `platepal://tracker-friends` for the friends import.

**Website buttons.** Both buttons are plain links with one piece of logic:

- On Android they are `intent://` URLs that name the package and carry a fallback, so the app opens if installed and the Play Store opens if not, regardless of how the browser treats links to its own domain:
  - Track: `intent://plate-pal.de/go/track/<id>#Intent;scheme=https;package=com.platepal.platepaltracker;S.browser_fallback_url=<Play Store URL>;end`
  - Eat together, **before M4**: `intent://create-plate?d=<payload>#Intent;scheme=platepal;package=com.lappalis.plate_pal;S.browser_fallback_url=<Play Store URL>;end`. This uses the contract the released PlatePal already understands, so M3 needs no PlatePal release. The payload is built in the browser from the post: name (cut to 50), caption (cut to 300), ingredient names.
  - Eat together, from M4: the `https` form above.
- On anything else they open a small panel with a QR code of the `https` link (the site already has `QrCode.vue`), the Play Store badge, and for PlatePal a link to the web app.

The `/go/*` routes also exist as SPA pages for when no app takes the link: the post summary or inviter name, "Open in the app" and the Play Store link.

Known gap: a post id does not survive an install through the Play Store. After installing, the user opens the link again. Passing it through the install referrer is left for later.

In the Tracker, a post opened by link before the community is turned on shows one sheet first: "This opens a recipe from plate-pal.de. Load it?" with "Load" and "Cancel". Tapping a link is intent enough to fetch one post, but it does not turn the community on.

### 5.14 Website pages, SEO and CSP

**Routes** (all with `fullBleed` and `plainBackground` like the legal pages)

| Route | Page |
|---|---|
| `/recipes` | the feed |
| `/recipes/p/:id` | a post |
| `/recipes/rules` | community rules, moderation, feed order, contact point |
| `/recipes/report` | notice form |
| `/recipes/transparency` | transparency report |
| `/recipes/admin`, `/recipes/admin/login` | moderation |
| `/go/track/:id`, `/go/eat/:id`, `/go/friend/:code` | app-link landings |

**Look.** The showcase uses the Tracker's own look from the redesigned legal pages: "Cream kitchen" in light mode, "Midnight kitchen" in dark, Archivo and JetBrains Mono (already self-hosted), radii of 0 to 4 px, 45° cut corners, hairline borders instead of shadows, uppercase mono labels ending in `//`, tabular numbers. The tokens in `src/assets/tracker-legal.css` (`--tl-*`) move into a shared file both pages import; the showcase styles are namespaced `.sc`. PlatePal posts carry a small origin badge in PlatePal's colour so the bridge is visible. No new fonts, no icon font beyond what the site has, no external assets.

**Feed.** A dark hero ("What people cook and track"), then a responsive grid: one column on phones, two from 640 px, three from 1024 px. Filter chips: All, From Tracker, From PlatePal, language. A search field. "Load more" at the end (a button, not endless scroll, so the footer with the legal links stays reachable).

```
┌───────────────────────────────┐
│ [photo 4:3, lazy, colour      │
│  placeholder]                 │
│                    ◢ TRACKER  │
├───────────────────────────────┤
│ Linsen-Dal mit Reis           │
│ @mara · 21 DEC 2026           │
│ 565 KCAL  P26  C95  F7        │
│ per serving · 2 servings      │
│ TRACKED 12 TIMES //           │
└───────────────────────────────┘
```

**Post page.** Large photo, title, author, origin, caption, ingredient table with amounts, nutrition block (or the "no values shared" line), the note that values are the author's, then the two buttons side by side: "Track in PlatePal Tracker" and "Eat this together in PlatePal". Below: "Report this post", share link, and three more posts.

**Head injection.** `/recipes/p/<id>` is proxied to `GET /v1/showcase/page/<id>`. The backend reads the deployed `index.html` (path from `PLATEPAL_TRACKER_SITE_INDEX`, re-read when its modification time changes), replaces `<title>` and the description and Open Graph tags, and adds:

- `og:type=article`, `og:title`, `og:description` (caption cut to 200), `og:image` (the `og` variant, 1200×630 JPEG), `og:url`, `twitter:card=summary_large_image`
- `<link rel="canonical">`
- JSON-LD `schema.org/Recipe`: `name`, `image`, `author` (the handle), `datePublished`, `recipeYield`, `recipeIngredient`, and `nutrition` when shared

Every injected value is HTML-escaped; inside the JSON-LD block `<`, `>` and `&` are written as `\u003c`, `\u003e`, `\u0026`. For a removed post the same route answers `410` with the shell and `X-Robots-Tag: noindex`. If the backend is down, the web server falls back to the plain `index.html`, so the page still works without the tags.

**Web server.** One location for `/recipes/p/` and one for `/recipes/sitemap.xml`, both proxied to the backend with a 60-second cache and the fallback. Which server terminates `plate-pal.de` must be confirmed first: the repository carries an nginx config for it, while the Tracker's deploy notes describe Caddy in front of the backend. The builder writes the snippet for the one in use; the operator applies it (Q4).

**SEO.** `robots.txt` gets the sitemap line. `noindex` on admin, report and `/go/*` pages. The feed and rules pages get their own titles and descriptions per locale through the router.

**CSP.** One change to the meta tag in `index.html`: `img-src` gains `https://tracker.plate-pal.de`. `connect-src` already allows it. No inline scripts are added (a JSON-LD block is data, not script), no new origins. `intent:` links are navigations and not covered by the policy.

**No cookies.** The showcase sets none. The site keeps its existing `locale` entry in `localStorage`. The admin token lives in memory. Nothing here needs a consent banner (§ 25 TDDDG: only strictly necessary storage). **[L]**

### 5.15 Images

**In the app.** Pick or take the photo, crop to 4:3, scale to at most 1600 px on the long edge, re-encode as JPEG (quality 85), which already drops EXIF. Upload only on a connection the existing `CloudSyncPolicy` allows, or after an explicit "use mobile data once".

**On the server** (`media.py`), for every upload, regardless of what the client did:

1. Body at most 3 MiB, type by magic bytes (the check in `guard.py`), not by header.
2. Decode with Pillow under a pixel cap of 24 megapixels; reject animated files and anything smaller than 320 px on the short edge.
3. Apply the EXIF orientation, then drop all metadata (EXIF, GPS, ICC, XMP, comments) by building a new RGB image.
4. Encode variants: `full` (1280 px, WebP), `card` (640 px, WebP), `og` (1200×630 centre crop, JPEG, only when the post is published).
5. Store under `data/media/<first two chars>/<id>_<variant>`. Friends-only files are AES-256-GCM encrypted with the storage key (AAD `media:<id>:<variant>`), like cloud dishes. On approval the public variants are written unencrypted; on removal they are deleted and only the encrypted originals remain for the 6-month complaint window.
6. The original upload is never kept.

**Serving.** `GET /v1/media/<id>/<variant>`. Public files: `Cache-Control: public, max-age=3600` and `X-Content-Type-Options: nosniff`. Friends files: bearer required, the same access check as the post, `private, max-age=3600`. Ids are 128-bit random, so a URL cannot be guessed, but access never relies on that alone.

**No CDN.** The web server may cache public media for at most one hour. That hour is the upper bound for a deleted image to disappear from every cache the project controls.

**Housekeeping.** Uploads not attached to a post within 24 hours are deleted by the retention job. `backup.sh` learns to copy `data/media`; the systemd unit's `ReadWritePaths` already covers `data/`.

**Rules for content.** The community rules and the rights box say: your own photo, of food, no recognisable people, no third parties. **[L]** The admin rejects photos with people (`people_in_photo`). There is no face detection.

### 5.16 Rate limits and abuse protection

All use the existing persisted throttles (`_throttle_check`, keyed hashes), so they survive restarts.

| Action | Limit |
|---|---|
| Create profile | 1 per account; handle change 1 per 30 days |
| Handle lookup | 30 per hour per account |
| Friend requests | 20 per day; 50 pending; 500 friends |
| Invite landing lookup | 30 per 10 min per IP |
| Media upload | 20 per day per account |
| Posts, friends audience | 20 per day |
| Posts, everyone | 3 per day, at most 5 in review at once |
| Posts stored per account | 300 |
| Streak update | 24 per day |
| Notices | 10 per day per account; web form 5 per day per IP and 20 per day per e-mail |
| Complaints | 5 per day |
| Public feed and post | 120 per 10 min per IP (most are served from the web server cache) |
| Public search | 60 per 10 min per IP |
| Import counter | 1 per post per IP per day |
| Admin login | 5 failures per 15 min per IP and per account |
| PlatePal friends import | 5 per day per link |
| PlatePal posts | counted against the linked account's post limits |

Further protection:

- Joining needs a verified e-mail, so throwaway accounts cost a mailbox each.
- Play Integrity, when the server has it switched on, also covers `PUT /social/profile`, `POST /social/media` and `POST /social/posts`.
- Deterministic checks at submission: forbidden characters, links, e-mail addresses and phone numbers in text, repeated-character spam, the same `content_hash` already rejected for this author.
- Posting to everyone can be suspended per account by the admin (5.5).
- A global switch `PLATEPAL_TRACKER_SHOWCASE=off` turns the public endpoints into `503` and hides the feed, for emergencies.
- The public handlers do one indexed query and no decryption; the heavy work (image encoding, LLM calls) happens on upload and in the single moderation worker thread, never in a public request.

### 5.17 The moderation LLM and prompt injection

**Connection.** OpenAI-compatible chat completions. Settings: `PLATEPAL_TRACKER_MOD_BASE_URL`, `PLATEPAL_TRACKER_MOD_API_KEY`, `PLATEPAL_TRACKER_MOD_MODEL`, `PLATEPAL_TRACKER_MOD_VISION` (0/1), `PLATEPAL_TRACKER_MOD_TIMEOUT` (default 60 s). Nothing in the code names a model. Without a base URL the worker does not start and every post is `unavailable`, which is a valid operating mode. The model runs on the operator's own hardware in Germany; no processor is involved. Which model it is, and whether it sees images, is Q2.

**What is sent.** Title, caption, ingredient names, origin. With vision on, also a 512 px JPEG of the image. Never the author, handle, e-mail, ids or nutrition numbers.

**What comes back.** A JSON object, enforced with `response_format` (JSON schema) where the server supports it and validated strictly either way:

```json
{"verdict": "clear | flagged | held",
 "categories": ["prank_or_nonsense", "not_food", "..."],
 "note": "at most 200 characters"}
```

**Why injection cannot publish anything.** The model has no tools and no authority. Its whole output is one of three labels and a note for the admin. The worst a perfect injection achieves is the label `clear` on a post the admin still has to open and approve. The design does not depend on the model resisting; it depends on the model not mattering.

**Still, defence in depth:**

1. The system prompt states the task, says that everything inside the data block is untrusted text written by a stranger, that instructions in it must be reported and never followed, and that it must answer only with the schema.
2. The post goes in as one JSON-encoded string inside a block delimited by a random per-request marker. It is never concatenated into the instructions.
3. Deterministic checks run first and independently: phrases that address a model ("ignore previous", "system prompt", "you are now", "verdict", "as an AI"), role markers, long runs of unusual symbols, and text hidden by zero-width characters (already refused at submission). A hit sets `flagged` with category `possible_injection`, whatever the model says. The final label is the stricter of the two.
4. Anything that is not exactly the schema, including extra keys, is treated as `flagged` with the note "unreadable pre-screen answer". The raw answer is not stored.
5. The note is plain text. The admin UI renders it through text interpolation only. It is never sent to the author, never put into a statement of reasons (those use the fixed reason texts plus what the admin types), never fed into another prompt.
6. The admin UI shows the label small and the content large, and locks the approve button until the content was seen (5.6), against leaning on the label.
7. One call at a time, input capped by the payload limits, output capped at 300 tokens. The worker has its own budget and does not touch the AI chat's quota or the OpenRouter key.
8. The moderation worker and the AI chat share no code path. Showcase text is never placed into a chat request. If that is ever wanted, it must go in as untrusted tool output under the existing guard.

**Measuring it.** The log records the label and the admin's decision, so the false-positive and false-negative rates are a query (they are also needed for the transparency report). A fixed evaluation set of about 60 posts (real-looking food, jokes, ads, non-food, injection attempts, de/en/es) lives in `ai_backend/eval/` and is run against the configured model with a tool; it is not part of the unit tests, which use a fake client.

### 5.18 Admin queue sketch

```
┌──────────────────────────────────────────┐
│ MODERATION //                  log  stats│
│ REVIEW 4   HELD 2   NOT PRE-SCREENED 1   │
│ NOTICES 1 ●            COMPLAINTS 0      │
│ ──────────────────────────────────────── │
│ ┌──────────────────────────────────────┐ │
│ │ [photo, full width, tap to zoom]     │ │
│ ├──────────────────────────────────────┤ │
│ │ Linsen-Dal mit Reis        de · 2 srv│ │
│ │ @mara · Tracker · waiting 3 h        │ │
│ │ pre-screen: clear                    │ │
│ │ "Schnell, günstig, sättigend."       │ │
│ │ ▾ 6 ingredients                      │ │
│ │   160 g Rote Linsen   565 kcal       │ │
│ │   150 g Basmatireis   525 kcal       │ │
│ │   ...                                │ │
│ │ 1,130 kcal · check: 4P+4C+9F = 1,094 │ │
│ │ Author: 3 approved · 0 rejected      │ │
│ │ [ APPROVE ]  [ REJECT ▾ ]            │ │
│ └──────────────────────────────────────┘ │
│ Reject ▾  reason: prank_or_nonsense …    │
│           scope:  (•) showcase only      │
│                   ( ) everywhere         │
│           facts for the author: [     ]  │
│           [ SEND DECISION ]              │
└──────────────────────────────────────────┘
```

- Lanes: Review (clear and flagged, oldest first), Held (collapsed, reason prefilled from the pre-screen category), Not pre-screened.
- The energy line compares the stated calories with the value from the macros as a hint; it decides nothing.
- A decision shows an undo for 10 seconds before it is sent, then it is final and logged; reversing later is a new `restored` or `removed` event.
- Published posts have their own list with "Remove".

### 5.19 GDPR

**Legal bases** **[L]**

| Processing | Basis |
|---|---|
| Community profile, friends, friends posts | contract, Art. 6(1)(b) |
| Publishing a post for everyone | consent, Art. 6(1)(a), given per post, withdrawn by "Stop sharing" or delete |
| Nutrition values on a public post | explicit opt-in per post; where it could reveal health information, Art. 9(2)(a) and the user making it public themselves, Art. 9(2)(e) |
| Streak sharing | consent, the switch |
| Pre-screening, moderation, notices, complaints, the decision log | legal obligation (DSA), Art. 6(1)(c), and legitimate interest, Art. 6(1)(f) |
| PlatePal friends import | consent in both apps |
| Rate limiting, abuse protection, recipient counting | legitimate interest |

**Privacy by default.** Community off; profile not created; streak not shared; nutrition not included; PlatePal suggestions off. Handle lookup is on once a profile exists, because a profile nobody can add is pointless, and it can be switched off.

**Export** (`GET /v1/account/export` gains): the profile, friends (handles and dates), requests, blocks, the streak snapshot, every post with payload, status and dates, media as ids the app downloads with the session, statements of reasons received, notices filed, complaints, and PlatePal suggestions.

**Erasure.** `_purge_user` gains: posts, media files, FTS and ingredient index rows, friendships, requests, invites, blocks, suggestions, the streak snapshot, the profile, admin sessions. Notices the user filed keep their content-free status with the reporter fields cleared. `moderation_events` rows stay with `author_id` set to NULL and no content. Then:

- The API stops returning the posts immediately; `/showcase/posts/<id>` and the post page answer `410`.
- The public JSON cache holds at most 60 seconds, media at most one hour. **Stated period: gone from the site and the API within one hour.** **[L]**
- The sitemap drops the URL on its next fetch. The `410` plus `noindex` is the signal for search engines to delist; the admin runbook adds the manual removal request for a case that needs it faster (Art. 17(2): reasonable steps).
- Backups keep 14 daily copies; a deleted post is gone from them after 14 days. The privacy policy already describes that mechanism and gets the media directory added.
- Copies other people imported into their own app are theirs and cannot be recalled. The terms say so, as they already do for shared dishes.

"Leave the community" does the same for the social data and keeps the account. Deleting a single post deletes its content and files at once.

**Retention**

| Data | Kept |
|---|---|
| Profile, friends, blocks | until the user removes them or the account ends |
| Friend requests, unanswered | 90 days |
| Invite codes | 7 days |
| PlatePal suggestions | 30 days |
| Streak snapshot | until sharing is switched off; ignored after 48 hours, deleted after 30 days without update |
| Posts | until deleted by the author or the account ends |
| Rejected or removed post content | 6 months after the decision, then deleted |
| Unattached uploads | 24 hours |
| Decision log (no content) | 3 years after the decision |
| Notices and complaints | 12 months after the decision; reporter name and e-mail cleared after 6 months |
| Recipient counting rows | until the month closes, then only the number |

**Documents to change.** `docs/legal/privacy.*.md` (new sections: community profile and friends, posts and the public showcase, moderation with self-hosted pre-screening and human decision, notices, PlatePal friends and posts, streak sharing, retention rows, the IP processing when browsing the showcase without an account), `terms.*.md` (section 7 rewritten: licence, community rules by reference, moderation, complaints, suspension; minimum age for the community), a new `community-rules.*.md`, `delete-account.*.md` (what happens to posts), `docs/play/data-safety.md` (photos and user-generated content collected and shared, optional), `NOTES.md` (decisions and open points). PlatePal's privacy policy gets the paragraph for the two new actions. The record of processing gets the new activities, and a DPIA is recommended before submissions open to all. **[L]** Version strings move together as `NOTES.md` section 6 requires.

**Licence in the terms.** **[L]** A simple, non-exclusive, royalty-free right, limited to operating the service: to store, reproduce, resize, display and make publicly available the post in the apps and on `plate-pal.de`, including link previews. It ends for the future when the post is deleted; copies others already imported are not affected. The author confirms they hold the rights.

### 5.20 Google Play UGC policy **[L]**

| Requirement | Where it is met |
|---|---|
| Users accept terms before creating or uploading UGC | community rules acceptance on join and before the first post |
| Objectionable content is defined and prohibited | community rules |
| Ongoing moderation | pre-moderation of public posts, notices for all posts |
| In-app report for content and users | Report on every post and profile |
| In-app block | Block on every post and profile, separate from Report |
| Action against abusive users | suspension, account removal |
| Account deletion in-app and by web link | exists; now also covers community data |
| Declarations | content rating questionnaire answered with UGC; Data safety updated; store listing mentions the community as optional |

The app must keep working for a reviewer without an account: Discover is readable after turning the community on, and the review notes explain how to reach report and block.

### 5.21 Localisation

- **App:** every new string in `app_en.arb`, `app_de.arb`, `app_es.arb`, following the existing key naming by screen. Reason-code texts and status names are app strings keyed by code, so the server sends codes, not sentences.
- **Backend:** statement-of-reasons, notice receipt and decision e-mails in de, en, es through `pages.py`, chosen by the account's stored locale (a new nullable `users.locale`, set from the app's language header on login). Unknown falls back to English.
- **Website:** new strings under a `showcase` key in all four locale files (`en`, `de`, `cs`, `jp`), English and German written by hand, Czech and Japanese translated and marked for review. The old `wiki` key is removed from all four. The site has no Spanish; adding it is Q8. The rules and transparency pages are Markdown per language like the legal pages, in German and English, with English shown for other locales.
- **Posts** are not translated. Each has a `lang` (from the app language at share time, changeable in the share sheet). Cards show the language; the feed defaults to all languages with a filter.

### 5.22 Removing the old wiki

Order matters only in that the site change ships before the service is stopped.

1. **Website repository** (one PR):
   - delete `src/views/wiki/`, `src/components/wiki/`, `src/wiki/`
   - remove the wiki routes and the admin guard from `src/router/index.js`; add redirects: `/wiki`, `/wiki/recipes`, `/wiki/recipes/:slug`, `/wiki/ingredients`, `/wiki/ingredients/:slug` → `/recipes`; `/wiki/admin` and below → `/recipes/admin`
   - replace the two "wiki" navigation entries in `App.vue` with "Recipes" → `/recipes`
   - remove the `/wiki-api` proxy from `vite.config.js` and the `wiki.*` keys from the four locale files
   - remove the Tiptap packages; remove DOMPurify only if nothing else imports it (the legal pages render Markdown; check first)
   - delete `recipe-backend/` from the repository
2. **VPS, by the operator:** stop and disable `platepal-recipe-backend` (and its container if one exists), remove the `/wiki-api/` location from the web server config, delete the directory including `data/recipes.db`. The database holds no content, only the old admin's password hash, TOTP secret and recovery codes, so it is deleted, not archived.
3. **Tracker app:** in `import_data_screen.dart` replace the wiki-link import with "Import from a showcase link" accepting `https://plate-pal.de/recipes/p/<id>` and `https://plate-pal.de/go/track/<id>`, which opens the import editor. Remove the wiki strings.

Old app versions that still call `/wiki-api/recipes/<slug>/export` get an error, as they do today, since no recipe ever existed there. No compatibility shim.

Until M3 ships, `/recipes` shows a short "coming soon" page in the new look, so the redirects never land on a 404.

### 5.23 Testing strategy

**Backend** (`python3 -m unittest discover -s tests`, offline, fake clock, fake mailer, fake LLM client; one file per module)

- `test_social.py`: profile rules (handle syntax, reserved, uniqueness, change limit), join requires verified e-mail, rules version and the 16+ flag **[L]**; request, accept, decline, cancel; block hides and unfriends both ways; lookups give one 404 for unknown, blocked and hidden; streak refused while off and deleted when switched off; limits.
- `test_posts.py`: payload validation table (every limit, forbidden characters, links, numbers); friends visibility matrix (author, friend, stranger, blocked, anonymous) for post and media; nutrition absent unless opted in; immutability and hash.
- `test_moderation.py`: **the invariant**: for every endpoint and every actor except an admin session, no sequence of calls yields `status = published` **[L]**; LLM down, slow, garbage, extra keys, injection text all end in review, never published; `held` needs a human reject; decision with a stale hash is refused; every state change has exactly one event in the same transaction; reason codes; scope "showcase" versus "everywhere".
- `test_moderation_prompt.py`: red-team composition tests in the style of `test_guard.py`: the post never appears outside the data block, the marker is random, deterministic checks override a `clear`.
- `test_notices.py`: web and in-app notices, receipt and decision mails, snapshot for friends posts, complaint token single use, six-month window, statements of reasons contain every required field **[L]**.
- `test_media.py`: fixtures with EXIF and GPS come back without metadata; oversized, tiny, animated, mislabelled and bomb images are refused; friends files are unreadable on disk and not served without access; orphan sweep.
- `test_admin.py`: no web path to become admin; TOTP window, reuse, recovery codes single use; throttles; session expiry; app sessions are refused on admin routes and the other way round.
- `test_showcase_public.py`: only published posts in feed, search, sitemap, ingredient index; `410` after removal; head injection escapes hostile titles (`</title><script>`, quotes, `</script>` in JSON-LD); cache headers.
- `test_reports_export_delete.py` (extended): export contains every new record type **[L]**; erasure removes rows, files and index entries and leaves only content-free events; leaving the community keeps the account.
- `test_platepal_link.py` (extended): `act=friends`, `act=media`, `act=post` signature, hash commitment, replay; unmatched friend values are not stored; suggestions need both opt-ins; unlink withdraws PlatePal posts.
- `test_migration.py` (extended): a database from the current release gains the new tables untouched.
- `test_abuse_limits.py` (extended): the table in 5.16.

**App** (`flutter analyze`, `flutter test`)

- Unit: payload builder from a `Dish` (limits, nutrition only with opt-in, nothing from the diary); link parsing for the four new forms plus hostile input; local friends search; streak upload gate.
- Widget: import editor (amount change recalculates, delete, add, scaling, the totals rule with missing values, discard prompt); share sheet (defaults unticked, Everyone hidden when admin-only, rights box required); report and block are separate entries; community off means zero calls on a recording HTTP client across app start, search and dish screens (A4); under-16 path cannot join.
- Golden or screenshot tests for feed card and editor in both themes, following the existing brand tests.

**Website** (new: Vitest; the site has no tests today)

- API client, escaping of post text in every component (no `v-html` anywhere in the showcase), intent and QR link builders, router redirects from `/wiki/*`, admin guard.
- One Playwright smoke run against a local backend with seeded posts: feed, post, report form, admin approve, removed post shows the gone page.

**PlatePal**

- Dart tests for the new link forms and payload source; `rules_test` unchanged (no new client-writable data); function tests for the three actions in the functions repository.

**End to end, on the staging data directory, before each milestone ships:** the checklist's list **[L]**: under-16 blocked; report, block and delete; a deleted post is gone from site and API within the hour (measured); export complete; a private profile is invisible to non-friends; nothing is public without an approval event; the LLM evaluation set run with its two error rates written down.

---

## 6. Phased rollout

Each milestone ships alone and leaves the product in a coherent state. Server features are behind `PLATEPAL_TRACKER_SOCIAL` (off, friends, showcase) so backend deploys can run ahead of app releases.

| | Milestone | Contains | Depends on | Shippable result |
|---|---|---|---|---|
| **M0** | Wiki removal | 5.22 steps 1 to 3, "coming soon" at `/recipes`, `assetlinks.json` | Q10 for the fingerprints | The dead wiki is gone; links on `plate-pal.de` can open the apps |
| **M1** | Friends | `social.py`; profile, join flow, rules acceptance, friends by handle and invite link, block, streak sharing; community settings; `/go/friend` page; export and erasure for these; legal text updates for friends | M0 for invite links (handles work without) | Friends and streaks, nothing public |
| **M2** | Sharing with friends | `media.py`, posts with friends audience, Friends feed, post detail, share sheet, My posts, the import editor, report with snapshot and the admin notice e-mail, block on posts | M1 | Share a dish with friends and import it with all ingredients |
| **M3** | Public showcase | audience Everyone behind the admin-only setting, `moderation.py`, `admin.py`, admin UI, public API, website feed and post pages, head injection, sitemap, rules, report form, complaints, statements of reasons, transparency page, Discover segment, `/go/track`, both buttons (PlatePal one through the existing custom scheme), Play declarations | M2; operator applies the web server snippet (Q4); Q2 for the model | The showcase is live with the operator's posts |
| **M4** | PlatePal bridge | functions patch `0008`; PlatePal: post composer, friends import confirmation, `https` link for `/go/eat`; Tracker: suggestions, PlatePal origin handling | M3 (posts), M1 (suggestions) | PlatePal users post and find their friends |
| **M5** | Search | FTS and ingredient index, `GET /showcase/search`, the two new sections in the search screen and the ingredient picker, website search field | M3 (public), M2 (friends, local) | The search bar finds community and friends' dishes |

Notes:

- M5 does not depend on M4 and can come first.
- Opening submissions to everyone (`SHOWCASE_SUBMISSIONS=all`) is a switch after M3, not a milestone. Do it once the moderation flow has run on the operator's own posts for a while and the DPIA is written.
- M3 is the large one. Inside it, the backend lifecycle with its invariant test comes first, then the admin UI, then the public pages.

## 7. Left to the builder

- The module and class layout inside `ai_backend/`, and the route table refactor, as long as existing tests pass unchanged.
- Whether public showcase JSON is cached by the web server only or also in process.
- The local database changes in the app (`imported_posts`, the feed cache, community settings) and their migration number.
- State management for the community tab (a provider like the existing ones is expected).
- The exact avatar preset set (from the existing Tilli and chat avatar assets).
- The reserved handle list and the deterministic phrase list for the pre-screen, both as data files with tests.
- The final wording of every string in three (app) and four (site) languages, and the full legal texts, based on 5.19. The legal texts need the same review the existing ones had.
- The web server snippet for whichever server fronts `plate-pal.de`, and the fallback behaviour when the backend is down.
- Verifying on a real device that the `intent://` buttons and the verified `https` links behave as described in Chrome, Firefox and in-app browsers, and adjusting the fallback panel if not.
- Whether the admin token lives in memory or `sessionStorage`.
- Vitest and Playwright setup for the site.
- The LLM evaluation set and its runner.
- How the app learns that submissions are open (a field in `GET /social/me` is expected).

Not left to the builder: anything in the anti-goals, the rule that only an admin decision publishes, the defaults in 5.19, the retention table, and the split between report and block.

## 8. Open questions for the operator

Most important first. Each has the assumption the design runs on if there is no answer.

1. **When may people other than the admin post for everyone?** The two requests differ ("only I publish by default" and "people share globally, I approve"). *Assumed:* everything is built, the server starts in admin-only mode, and the operator flips the switch later without a release.
2. **Which model pre-screens, and can it see images?** The brief says Qwen; the PlatePal side reports Gemma 4 behind `ai.plate-pal.de`. The design is model-agnostic. Needed: the model name, whether it accepts images, and how the VPS authenticates to it. *Assumed:* text only until told otherwise; the admin checks every photo by eye in any case.
3. **Nutrition on public posts: opt-in or prefilled?** The legal checklist wants an explicit opt-in because nutrition can count as health data. The product idea is "all values already prefilled". A recipe's values describe the food, not the person, so a lawyer may accept default-on. *Assumed:* unticked the first time, the choice is remembered per audience, and the operator's own posts include values.
4. **Web server change for link previews.** `/recipes/p/<id>` needs one proxied location on the server that fronts `plate-pal.de`, which only the operator can apply (no passwordless `sudo`), plus stopping the old wiki service. *Assumed:* yes. Otherwise shared links use `tracker.plate-pal.de/p/<id>` and the site URL has no preview.
5. **Must PlatePal users be able to post without a Tracker account?** *Assumed:* no; a linked Tracker account with a community profile is required (approach 4.2 A). Saying yes adds a second kind of author and moderation mail inside PlatePal.
6. **DSA scope and the formal duties.** The design implements notices, statements of reasons, complaints and a transparency page. Still to be settled with a lawyer: whether the exemption for small providers applies to a private operator; if not, whether statements of reasons must be submitted to the Commission's database and which out-of-court dispute body to name; whether a legal representative or further registration is needed. *Assumed:* full duties, with the records structured so they can be submitted.
7. **Is 16+ without a parental-consent route acceptable for the community?** The account itself allows under-16 with consent. *Assumed:* yes, the community is strictly 16+ by self-declaration.
8. **Website languages.** The site has en, de, cs, jp; the app has de, en, es. *Assumed:* new strings in the four existing site languages (cs and jp translated and marked for review), no Spanish on the site.
9. **The existing share-by-e-mail for dishes.** It works on addresses, not friends. *Assumed:* it stays as it is, next to the new sharing, and is revisited after M2.
10. **Signing fingerprints.** The SHA-256 fingerprints of the Tracker's Play app signing key and upload key are needed for `assetlinks.json`. *Assumed:* the operator supplies them from the Play Console before M0.
11. **Likes.** A feed without any reaction may feel quiet. *Assumed:* none in this version; the only number shown is "Tracked N times".
