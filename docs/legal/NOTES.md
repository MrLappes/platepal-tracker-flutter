# Legal texts – notes, sources, decisions, open TODOs

Status: drafts for review. Not legal advice. All research performed 2026-12-19.

## 1. Sources (accessed 2026-12-19)

| Topic | Source | Notes |
|---|---|---|
| OpenRouter privacy policy | https://openrouter.ai/privacy (Last Updated: December 2, 2026) | Lists SCCs (Art. 46) and adequacy (Art. 45) for EEA transfers. Does NOT mention the EU-US DPF. Says OpenRouter does not use inputs/outputs for its own training; model providers may. Requests: privacy@openrouter.ai. |
| OpenRouter DPA | https://openrouter.ai/assets/data-processing-agreement.pdf (found via search; not opened in full) | Search result says the DPA exists; a Zendesk article says the GDPR DPA is for enterprise customers. [[TODO: confirm with OpenRouter whether a DPA is available to a free-tier user]] |
| Hostinger DPA | https://www.hostinger.com/legal/dpa (fetched). Last revised 2026-11-27. | Processor DPA. Contracting entities: Hostinger International Ltd. (Cyprus), Hostinger UK Ltd., Hostinger Global S.à r.l. SCCs Modules 2 and 3 (Decision 2021/914), UK addendum. Competent supervisory authority for the SCCs: Cyprus. Breach notice "without undue delay". Sub-processors listed in Appendix 3. |
| United Domains AVV | Search only (no United Domains-specific result) | Not found. [[TODO: obtain from the United Domains customer area or request it; the DPA must be in place for the e-mail processing]] |
| BayLDA contact | https://www.lda.bayern.de/de/kontakt.html (fetched) | Postal: Postfach 1349, 91504 Ansbach. Visitor address: Promenade 18, 91522 Ansbach. Phone +49 (0) 981 180093-0, poststelle@lda.bayern.de. Sources disagreed on Promenade 18 vs 27; the official contact page says 18. The English flyer and some secondary sites say 27. Use the official contact page. |
| EU-US DPF list | https://www.dataprivacyframework.gov/list (fetched; dynamic page, no entries returned) | OpenRouter and Google LLC could not be verified. [[TODO: check the DPF list manually for Google LLC (expected to be listed) and for GitHub, Inc.]] |
| AI Act Art. 50 | Search results: Ropes & Gray, Morgan Lewis, CMS, Usercentrics, Goodwin (secondary sources, 2026-08 articles). Commission AI Act Explorer noted as amended. | Art. 50 applied from 2 August 2026 for 50(1), (3), (4) (chatbot disclosure). Art. 50(2) marking: sources say 2 December 2026; Goodwin says 2 December 2027 (outlier). [[TODO: verify in the Official Journal text of Regulation (EU) 2026/1744 as cited]] |
| ODR platform | Regulation (EU) 2024/3228, https://eur-lex.europa.eu/eli/reg/2024/3228 (search result); Commission and consultants confirm the platform closed 20 July 2025 | Repeals Regulation 524/2013 with effect from 20 July 2025. No trader must link to the platform any more. |
| Google Play account deletion | https://support.google.com/googleplay/android-developer/answer/13327111 (fetched) | In-app deletion path and web link required for apps with account creation. Data retention must be disclosed in the privacy policy. |
| Google Play AI-Generated Content policy | https://support.google.com/googleplay/android-developer/answer/14094294 (search result) and Android developers blog 2024-06 (https://android-developers.googleblog.com/2024/06/enabling-safe-ai-experiences.html) | In-app reporting of offensive AI content required; test documentation recommended. No separate declaration form was found in search. [[TODO: check Play Console for a generative-AI declaration form]] |
| Health Connect policy | https://support.google.com/googleplay/android-developer/answer/12991134 (fetched) | Sale and advertising prohibited; approved use cases listed; no limited-use statement or account-deletion text on this page. |
| Google Health API developer and user data policy | https://developers.google.com/health/policies/health-api-developer-user-data-policy (search result) | Source of the "Limited Use" statement and the prohibition on ads and on transfer to data brokers. Applies to Google Health API, and is used here as the conservative benchmark for Health Connect data. |
| DDG § 5 | Digitale-Dienste-Gesetz (in force 14 May 2024, replaces TMG). Known statute; not fetched in this run. | Impressum requirement for geschäftsmäßige, in der Regel gegen Entgelt angebotene Telemedien. Name, address, e-mail required (§ 5 Abs. 1 Nr. 1 and 2). |
| § 25 TDDDG | Telekommunikation-Digitale-Dienste-Datenschutz-Gesetz. Known statute; not fetched in this run. | Consent for access to terminal equipment, with exemption for strictly necessary access (§ 25 Abs. 2 Nr. 2). |
| VSBG § 36 | Verbraucherstreitbeilegungsgesetz. Known statute; not fetched in this run. | Duty to inform on dispute resolution only for businesses (Unternehmer) that are obliged or willing to take part. |

## 2. Decisions

- **Impressum under § 5 DDG (not TMG).** § 5 DDG strictly applies to geschäftsmäßige, in der Regel gegen Entgelt angebotene Telemedien. A free, non-commercial app may fall outside that scope, but the website, store listing and donation link make the duty a low-cost safe choice. The Impressum is published anyway.
- **No § 18 Abs. 2 MStV statement.** This applies only to journalistic-editorial telemedia. The app and website have no such content, so the statement is omitted from the Impressum.
- **No VSBG statement.** The operator is a private person without commercial activity and not an Unternehmer within § 14 BGB. § 36 VSBG applies only to businesses. The Impressum states that the operator is neither obliged nor willing to take part. This sentence is a belt-and-braces statement and can be removed.
- **ODR link.** The EU ODR platform was closed on 20 July 2025. The Impressum says so, because older templates still link to it. No link is needed.
- **Controller.** The operator is the controller for all server-side processing and for any processing of data the operator receives. For data that stays on the device, the operator does not process personal data; the privacy policy says so.
- **Supervisory authority.** BayLDA (Bavarian authority for private-sector data protection, Ansbach). Confirmed by the official contact page. The authority is competent for the operator as a Bavarian controller.
- **No data protection officer.** None appointed. Art. 37 GDPR does not require one for a private person with no large-scale special-category processing. [[TODO: legal review of whether managed AI with health context triggers Art. 37(1)(c)]]
- **Health data basis.** Art. 9(2)(a) explicit consent for managed AI with health-related context, and for Health Connect. Local-only processing needs no basis from the operator.
- **Age.** Accounts and managed AI require 16 or parental consent (Art. 8 GDPR, German age 16). Play target audience 13+. The local diary has no age gate.
- **Consumer law for free service.** Where personal data is the consideration for a service, §§ 327 ff. BGB (digital products) may apply to the account and managed AI. The terms do not exclude these rights.
- **Liability.** The terms exclude liability only as permitted: no exclusion for intent, gross negligence, injury to life, body or health, or under the Product Liability Act. For slight negligence, liability is limited to cardinal obligations. The analogy to §§ 521 and 599 BGB (liability of gratuitous providers) is not relied on as a full exclusion; the draft flags it for review.
- **Governing law.** German law with the Rome I mandatory-rules caveat for EU consumers.
- **AI disclosure.** Art. 50(1) disclosure in the chat screen and consent dialog. Art. 50(2) marking for generated text: the app labels AI output as AI-generated. [[TODO: confirm the date and whether the operator is a provider or a deployer under the AI Act; the app uses a third-party model]].
- **Retention.** Usage ledger 13 months (per API contract). AI reports 6 months (per contract). Inactive accounts 24 months (per contract). Backups: the requested "14 days daily and 6 months rotation" is not in the API contract. Marked as TODO everywhere.
- **Health Connect data.** Not sent to any server or AI provider. Stated in privacy policy section 7 and in the Play declaration.
- **Community and showcase (spec 2026-12-21, section 6.2, launch slice 2026-12-22).** The texts describe only what the slice does: the operator is the only author (`PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS=admin`); posts are private until shared with everyone; only an admin approval publishes; the pre-screening model is self-hosted on the operator's own hardware, flags only, receives text only (no images), and no code names a model; a human decides every post (no Art. 22 decision); minimum age 16, strictly, no parental route; report and block are separate. Not described because not in the slice: friends, friends posts, streak sharing, PlatePal authors, search, e-mailed statements of reasons and the reporter's complaint link (the rules name info@plate-pal.de and the 6-month period instead).
- **Nutrition switch.** On by default for Tracker posts, visible on the share sheet, preview shows the values, can be turned off per post (operator decision). Open point 3 of spec 8b.
- **Content licence.** Simple, non-exclusive, royalty-free, limited to operating the service, ends for the future on deletion, copies already imported cannot be recalled (terms section 7, community rules section 5).
- **Register.** All German legal texts, including the community rules, address the reader formally ("Sie"), like the existing approved documents. Only the app UI uses "du".
- **Play declaration.** Data safety answers in docs/play/data-safety.md. Health app declaration yes. Content rating and target audience 13+.

## 3. Facts used and where they come from

- Controller and contact: docs in `api-contract.md` (scratchpad) and the task brief.
- Public URLs: `api-contract.md` (privacy, terms, delete-account, impressum on plate-pal.de).
- Endpoints: `api-contract.md`. Account and sharing endpoints in `lib/services/account/platepal_account_service.dart`.
- Data processed locally: `lib/` grep (dishes, meals, profile, chat, Health, diagnostic log, backup, Open Food Facts, recipe import, GitHub avatars in `lib/screens/settings/contributors_screen.dart`).
- Managed AI default base URL `https://tracker.plate-pal.de/v1`: `lib/services/chat/openai_service.dart`.
- Recipe import fetches the chosen page on the device: `lib/services/chat/recipe_import_service.dart`.
- Diagnostic log limits (20 entries, text removal): `PRIVACY.md` (existing text, retained); code to be re-checked.
- No analytics or crash SDKs in `pubspec.yaml`.

## 4. Gaps between the contract and the code on this branch (must be closed before publication)

The branch `docs/legal-texts` was created from `code/merge-all-branches`. The following features in the API contract are **not present** in the code on this branch, so the legal texts describe the intended behaviour:

- `POST /v1/auth/register` fields `accepted_terms_version` and `age_confirmed` (no match in `lib/` or `ai_backend/`).
- Email verification endpoints and the `platepal_email_unverified` (403) response.
- `POST /v1/ai/report` (AI malfunction reports) and the in-app report action.
- `GET /v1/account/export` and an in-app export entry for account data.
- `POST /v1/auth/delete-request` and `GET/POST /v1/auth/delete-confirm` (web deletion).
- Inactive-account cleanup (24 months) and the usage ledger 13-month retention.
- Provider `data_collection=deny` on OpenRouter requests (no match in `ai_backend/server.py`).
- The app calls `/auth/*` and `/dishes/*` relative to its account base URL (`lib/services/account/platepal_account_service.dart`); the contract writes `/v1/...`. Confirm the base URL ends in `/v1` so the paths match.
- The consent text (AI-notice) must be shown before the first managed AI request, and its version stored as `2026-12-19`.

Also: `PRIVACY.md` on the pre-existing main branch says AI chat is bring-your-own-key only and the effective date is 2026-12-16. It has been replaced by a pointer and the English policy.

## 5. Open TODOs (all also marked inline in the files)

1. Confirm the Hostinger VPS data-centre country (privacy section 5).
2. Obtain or confirm the United Domains AVV and processing location.
3. Confirm the OpenRouter DPA availability and the data_collection=deny setting in the deployed backend.
4. Verify DPF listing for Google LLC and GitHub, Inc. (dataprivacyframework.gov list is dynamic; check manually). Also check the providers actually routed to.
5. Confirm server log retention and backup schedule and rotation (14 days daily, 6 months) and whether deleted data is purged from backups.
6. Confirm whether AI reports are deleted at account deletion or after 6 months.
7. Confirm whether plate-pal.de sets cookies (affects § 25 TDDDG statement).
8. Confirm the Art. 50(2) date (2 Dec 2026 per most sources) and the operator's role under the AI Act.
9. Legal review of the liability clause (§§ 521, 599 BGB analogy; § 327 BGB applicability).
10. Check the Play Console for a generative-AI declaration form.
11. Confirm the Play data-safety mapping (health info fields; whether the Open Food Facts call counts as sharing; server logs).
12. Confirm the German UI labels used in the guides: "App Zurücksetzen", "Konto löschen" (German for screensAccountDelete), the AI report action and label, and "Daten exportieren".
13. Confirm the LICENSE covers `ai_backend/`.
14. Decide whether the Impressum's VSBG sentence stays (optional).
15. Confirm the Impressum details: the operator's phone number is not published (email is sufficient under § 5 Abs. 1 Nr. 2 DDG).
16. Confirm the deletion flow is implemented as in the contract (web form, 24 hours, single-use, identical response).
17. Confirm the minimum age and parental consent UI is present before the first managed AI request.

Open points added for the community texts (all drafts; the lawyer points are 8b of the spec):

18. Mike approves the wording of the community rules, the licence clause, the photo-rights clause and the changed privacy policy and terms. Remove the `<!-- DRAFT` comments only after that. Task 27 copies the texts to the website.
19. Name the certified out-of-court dispute settlement body in the community rules, section 7 (marked `[[TODO]]` there), or confirm that none is needed (spec 8b, 2).
20. Confirm where the self-hosted moderation model runs (the texts say "the operator's own hardware"; the brief mentioned Germany, which is not stated as a fact) and add the location if it should be named.
21. Confirm that a visible, pre-set nutrition switch is enough, or change the default to off (spec 8b, 3).
22. Confirm the legitimate-interest basis for the pre-screening and whether a formal DPIA is needed (spec 8b, 7); the record of processing (Art. 30) needs the new activities P to S.
23. Authors aged 16 and 17: whether accepting the rules and granting the licence is effective without a parent (spec 8b, 5).
24. Confirm the 48-hour target for deciding notices that the community rules state as an aim.
25. Confirm the German UI labels the texts use: "Meine Beiträge", the menu "Mehr" with "Community verlassen und meine Beiträge löschen" (Community → My posts → menu), "Melden", "Blockieren".
26. Mike to answer: how does the VPS reach the moderation model on his own PC (his own VPN or a tunnel run by a third party)? If a third party carries the traffic, it must be listed as a recipient in the privacy policy (section 5), and the statement "no third party receives the text" in rows Q and the rules must change.

## 6. Versioning

The privacy policy, the terms and the community rules carry "Version 2026-12-22". The community rules version must equal `RULES_VERSION` in `ai_backend/social.py` and `LegalLinks.communityRulesVersion`; the terms and privacy version equals `LegalLinks.termsVersion` (moved to 2026-12-22 with this change). The AI notice and `LegalLinks.aiConsentVersion` stay at 2026-12-19 because the AI consent text did not change. `test/legal/legal_docs_test.dart` pins these values. The root `PRIVACY.md` is an exact copy of `docs/legal/privacy.en.md` and is re-copied whenever that file changes.
