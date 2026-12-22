import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Supplies the `X-PlatePal-Integrity` header value for a request body.
abstract class IntegrityTokenSource {
  /// A token bound to [requestBody], or null when none can be produced. The
  /// server decides whether a missing token is acceptable.
  Future<String?> tokenFor(String requestBody);

  /// Like [tokenFor] for a body that is raw bytes (a photo), bound to the
  /// SHA-256 of exactly those bytes.
  Future<String?> tokenForBytes(List<int> requestBody);
}

/// Name of the header the PlatePal server reads the token from.
const String integrityHeader = 'X-PlatePal-Integrity';

/// Google Play Integrity (standard request) through a small Android channel.
///
/// The token is bound to the SHA-256 (lowercase hex) of the exact UTF-8 request
/// body, which the server recomputes. Unavailable on non-Android platforms,
/// without Google Play, on emulators without it, or when the build has no
/// `PLATEPAL_CLOUD_PROJECT_NUMBER`: all of these return null and the request
/// goes out without a token.
class PlayIntegrityService implements IntegrityTokenSource {
  PlayIntegrityService({MethodChannel? channel, String? cloudProjectNumber})
    : _channel = channel ?? const MethodChannel(channelName),
      _projectNumber = cloudProjectNumber ?? configuredProjectNumber;

  static const String channelName = 'com.platepal.platepaltracker/integrity';
  static const String configuredProjectNumber = String.fromEnvironment(
    'PLATEPAL_CLOUD_PROJECT_NUMBER',
  );
  static const Duration _timeout = Duration(seconds: 10);

  /// Replaceable in tests.
  static IntegrityTokenSource instance = PlayIntegrityService();

  final MethodChannel _channel;
  final String _projectNumber;

  /// Lowercase hex SHA-256 of the UTF-8 bytes of [body] (what the server checks).
  static String requestHash(String body) =>
      sha256.convert(utf8.encode(body)).toString();

  @override
  Future<String?> tokenFor(String requestBody) =>
      _token(requestHash(requestBody));

  @override
  Future<String?> tokenForBytes(List<int> requestBody) =>
      _token(sha256.convert(requestBody).toString());

  Future<String?> _token(String hash) async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    final project = int.tryParse(_projectNumber);
    if (project == null) return null;
    try {
      final token = await _channel
          .invokeMethod<String>('requestToken', {
            'cloudProjectNumber': project,
            'requestHash': hash,
          })
          .timeout(_timeout);
      return (token == null || token.isEmpty) ? null : token;
    } on Object catch (e) {
      debugPrint('Play Integrity unavailable: $e');
      return null;
    }
  }
}
