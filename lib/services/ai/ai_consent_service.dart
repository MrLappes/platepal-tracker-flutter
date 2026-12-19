import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/legal_links.dart';

/// Which AI provider path a request would use.
enum AiMode {
  /// PlatePal AI: PlatePal server, then OpenRouter, then a model provider.
  managed,

  /// The user's own API key, sent directly to the provider they configured.
  byok,
}

/// Thrown by the AI client when the user has not (or no longer) consented to
/// sending data to the AI path used by [mode].
class AiConsentRequiredException implements Exception {
  const AiConsentRequiredException(this.mode);

  final AiMode mode;

  @override
  String toString() => 'AiConsentRequiredException(${mode.name})';
}

/// The stored consent for one [AiMode].
class AiConsentRecord {
  const AiConsentRecord({
    required this.mode,
    required this.version,
    required this.acceptedAt,
  });

  final AiMode mode;
  final String version;
  final DateTime acceptedAt;
}

/// Stores and checks the user's consent to send data to an AI provider.
///
/// Consent is kept per [AiMode] and is only valid for the current
/// [LegalLinks.aiConsentVersion]; a new version asks again.
class AiConsentService {
  const AiConsentService._();

  static String _versionKey(AiMode mode) => 'ai_consent_version_${mode.name}';
  static String _timestampKey(AiMode mode) => 'ai_consent_at_${mode.name}';

  static Future<AiConsentRecord?> read(AiMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final version = prefs.getString(_versionKey(mode));
    final at = DateTime.tryParse(prefs.getString(_timestampKey(mode)) ?? '');
    if (version == null || at == null) return null;
    return AiConsentRecord(mode: mode, version: version, acceptedAt: at);
  }

  /// True only if the user accepted the current consent version for [mode].
  static Future<bool> hasConsent(AiMode mode) async {
    final record = await read(mode);
    return record != null && record.version == LegalLinks.aiConsentVersion;
  }

  static Future<void> grant(AiMode mode, {DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_versionKey(mode), LegalLinks.aiConsentVersion);
    await prefs.setString(
      _timestampKey(mode),
      (now ?? DateTime.now()).toUtc().toIso8601String(),
    );
  }

  /// Withdraws consent for every mode; AI features stay locked until the user
  /// accepts again.
  static Future<void> withdrawAll() async {
    final prefs = await SharedPreferences.getInstance();
    for (final mode in AiMode.values) {
      await prefs.remove(_versionKey(mode));
      await prefs.remove(_timestampKey(mode));
    }
  }

  /// Throws [AiConsentRequiredException] unless consent for [mode] is valid.
  static Future<void> requireConsent(AiMode mode) async {
    if (!await hasConsent(mode)) throw AiConsentRequiredException(mode);
  }
}
