/// Public legal documents and version strings shared by the app, the website
/// and the backend. Bump [aiConsentVersion] / [termsVersion] when the texts
/// change in a way that needs a fresh confirmation from the user.
class LegalLinks {
  const LegalLinks._();

  static const String privacyPolicyUrl = 'https://plate-pal.de/tracker/privacy';
  static const String termsUrl = 'https://plate-pal.de/tracker/terms';
  static const String deleteAccountUrl =
      'https://plate-pal.de/tracker/delete-account';
  static const String aiNoticeUrl = 'https://plate-pal.de/tracker/ai';
  static const String impressumUrl = 'https://plate-pal.de/impressum';

  /// The community rules, shown before the community is turned on.
  static const String communityRulesUrl = 'https://plate-pal.de/recipes/rules';

  /// Version of the community rules. Moves together with `RULES_VERSION` in
  /// the backend's `social.py`.
  static const String communityRulesVersion = '2026-12-22';

  /// The tester steps pages. The app holds no Play link: these pages do, so a
  /// changed link needs no app release.
  static const String testPlatePalUrl = 'https://plate-pal.de/go/test/platepal';
  static const String testTrackerUrl = 'https://plate-pal.de/go/test/tracker';

  /// The public page of a showcase post.
  static String showcasePostUrl(String id) =>
      'https://plate-pal.de/recipes/p/${Uri.encodeComponent(id)}';

  /// Version of the AI data consent text the user accepted.
  static const String aiConsentVersion = '2026-12-19';

  /// Version of the terms of use sent with account registration.
  static const String termsVersion = '2026-12-19';
}
