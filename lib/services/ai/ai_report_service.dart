import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../../utils/feedback_mail.dart';
import '../chat/openai_service.dart';
import '../secure_key_store.dart';

/// What the user says was wrong with an AI answer. [apiValue] is the contract
/// value sent to `POST /v1/ai/report`.
enum AiReportCategory {
  incorrectNutrition('incorrect_nutrition'),
  harmfulAdvice('harmful_advice'),
  offensive('offensive'),
  other('other');

  const AiReportCategory(this.apiValue);
  final String apiValue;
}

enum AiReportFailure { rateLimited, unauthorized, network, server }

class AiReportException implements Exception {
  const AiReportException(this.failure, {this.statusCode});

  final AiReportFailure failure;
  final int? statusCode;

  @override
  String toString() => 'AiReportException(${failure.name}, $statusCode)';
}

/// Sends AI malfunction reports to the PlatePal backend, or builds the
/// prefilled email used for own-key mode and offline use.
class AiReportService {
  AiReportService({
    http.Client? httpClient,
    Future<String?> Function()? tokenReader,
    Future<String?> Function()? appVersionReader,
  }) : _httpClient = httpClient,
       _readToken = tokenReader ?? SecureKeyStore.readAccountToken,
       _readAppVersion = appVersionReader ?? _packageVersion;

  static const int maxCommentLength = 1000;
  static const int maxExcerptLength = 2000;
  static const Duration _timeout = Duration(seconds: 20);

  final http.Client? _httpClient;
  final Future<String?> Function() _readToken;
  final Future<String?> Function() _readAppVersion;

  static Future<String?> _packageVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version}+${info.buildNumber}';
    } catch (_) {
      return null;
    }
  }

  /// Whether a report can go to the PlatePal server: the user has a PlatePal
  /// account session, and the answer came from the managed path or has a
  /// request id.
  Future<bool> canReportViaServer({required bool managedMode}) async {
    if (!managedMode) return false;
    final token = await _readToken();
    return token != null && token.isNotEmpty;
  }

  static String? clip(String? text, int max) {
    if (text == null) return null;
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.length <= max ? trimmed : trimmed.substring(0, max);
  }

  /// Request body of `POST /v1/ai/report`.
  Future<Map<String, dynamic>> buildPayload({
    required AiReportCategory category,
    String? requestId,
    String? model,
    String? comment,
    String? messageText,
    bool includeText = false,
    String? locale,
  }) async {
    return {
      'request_id': requestId,
      'model': model,
      'category': category.apiValue,
      'comment': clip(comment, maxCommentLength),
      'message_excerpt': includeText ? clip(messageText, maxExcerptLength) : null,
      'app_version': await _readAppVersion(),
      'locale': locale,
    };
  }

  /// Sends the report; returns the report id. Throws [AiReportException].
  Future<String?> submit({
    required AiReportCategory category,
    String? requestId,
    String? model,
    String? comment,
    String? messageText,
    bool includeText = false,
    String? locale,
  }) async {
    final token = await _readToken();
    if (token == null || token.isEmpty) {
      throw const AiReportException(AiReportFailure.unauthorized);
    }
    final body = jsonEncode(
      await buildPayload(
        category: category,
        requestId: requestId,
        model: model,
        comment: comment,
        messageText: messageText,
        includeText: includeText,
        locale: locale,
      ),
    );
    final uri = Uri.parse('${OpenAIService.managedBaseUrl}/ai/report');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final http.Response response;
    try {
      final client = _httpClient;
      response =
          await (client != null
                  ? client.post(uri, headers: headers, body: body)
                  : http.post(uri, headers: headers, body: body))
              .timeout(_timeout);
    } on TimeoutException {
      throw const AiReportException(AiReportFailure.network);
    } on http.ClientException {
      throw const AiReportException(AiReportFailure.network);
    }
    if (response.statusCode == 200 || response.statusCode == 201) {
      try {
        return (jsonDecode(response.body) as Map)['id']?.toString();
      } catch (_) {
        return null;
      }
    }
    throw AiReportException(switch (response.statusCode) {
      429 => AiReportFailure.rateLimited,
      401 || 403 => AiReportFailure.unauthorized,
      _ => AiReportFailure.server,
    }, statusCode: response.statusCode);
  }

  /// Prefilled report email for own-key mode or offline use. Nothing is sent
  /// until the user sends it from their mail app.
  Future<Uri> buildMailUri({
    required String subject,
    required String categoryLabel,
    required String commentLabel,
    required String textLabel,
    String? requestId,
    String? model,
    String? comment,
    String? messageText,
    bool includeText = false,
    String? locale,
  }) async {
    final lines = <String>[
      'Category: $categoryLabel',
      if (clip(comment, maxCommentLength) case final c?) '$commentLabel: $c',
      if (model != null) 'Model: $model',
      if (requestId != null) 'Request id: $requestId',
      'App version: ${await _readAppVersion() ?? 'unknown'}',
      if (locale != null) 'Locale: $locale',
      if (includeText && clip(messageText, maxExcerptLength) != null)
        '\n$textLabel:\n${clip(messageText, maxExcerptLength)}',
    ];
    return Uri(
      scheme: 'mailto',
      path: developerContactEmail,
      query:
          'subject=${Uri.encodeComponent(subject)}'
          '&body=${Uri.encodeComponent(lines.join('\n'))}',
    );
  }
}
