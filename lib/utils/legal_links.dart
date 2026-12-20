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

  /// Version of the AI data consent text the user accepted.
  static const String aiConsentVersion = '2026-12-19';

  /// Version of the terms of use sent with account registration.
  static const String termsVersion = '2026-12-19';
}
