import 'package:platepal_tracker/utils/legal_links.dart';

/// SharedPreferences values for a user who already agreed to AI data sharing
/// in both modes, so tests of the AI client do not hit the consent gate.
Map<String, Object> aiConsentPrefs([Map<String, Object> extra = const {}]) => {
  'ai_consent_version_managed': LegalLinks.aiConsentVersion,
  'ai_consent_at_managed': '2026-12-19T10:00:00.000Z',
  'ai_consent_version_byok': LegalLinks.aiConsentVersion,
  'ai_consent_at_byok': '2026-12-19T10:00:00.000Z',
  ...extra,
};
