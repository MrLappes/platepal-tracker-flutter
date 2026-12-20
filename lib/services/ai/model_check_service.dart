import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../chat/openai_service.dart';
import 'model_advisor.dart';

/// Why a model check could not produce advice.
enum ModelCheckFailure {
  /// No key / unusable key, or the endpoint rejected it.
  auth,

  /// The endpoint could not be reached or timed out.
  network,

  /// The endpoint answered but not with a usable model list.
  server,
}

class ModelCheckException implements Exception {
  const ModelCheckException(this.failure, {this.statusCode});

  final ModelCheckFailure failure;
  final int? statusCode;

  @override
  String toString() => 'ModelCheckException($failure, $statusCode)';
}

/// Asks an OpenAI-compatible API which models it currently offers and turns
/// the answer into [ModelAdvice] for the configured model.
///
/// Works with any provider that implements `GET /v1/models`; the different
/// response shapes of OpenAI, OpenRouter, Ollama and friends are accepted.
class ModelCheckService {
  ModelCheckService({http.Client? httpClient}) : _httpClient = httpClient;

  final http.Client? _httpClient;

  static const Duration timeout = Duration(seconds: 20);

  Future<ModelAdvice> check({
    required String apiKey,
    String? customBaseUrl,
    required String configuredModel,
  }) async {
    final key = apiKey.trim().replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '');
    if (key.isEmpty) {
      throw const ModelCheckException(ModelCheckFailure.auth);
    }

    final Uri baseUrl;
    try {
      baseUrl = OpenAIService.normalizeBaseUrl(customBaseUrl);
    } on OpenAIServiceException {
      throw const ModelCheckException(ModelCheckFailure.server);
    }

    final client = _httpClient ?? http.Client();
    final http.Response response;
    try {
      final request = client.get(
        Uri.parse('$baseUrl/models'),
        headers: {'Authorization': 'Bearer $key'},
      );
      response = await request.timeout(timeout);
    } on TimeoutException {
      throw const ModelCheckException(ModelCheckFailure.network);
    } on http.ClientException {
      throw const ModelCheckException(ModelCheckFailure.network);
    } finally {
      if (_httpClient == null) client.close();
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw ModelCheckException(
        ModelCheckFailure.auth,
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode != 200) {
      throw ModelCheckException(
        ModelCheckFailure.server,
        statusCode: response.statusCode,
      );
    }

    final ids = parseModelIds(response.body);
    if (ids.isEmpty) {
      throw const ModelCheckException(ModelCheckFailure.server);
    }

    return ModelAdvisor.evaluate(
      configuredModel: configuredModel,
      availableModels: ids,
    );
  }

  /// Extracts ids from the shapes seen in the wild:
  /// `{"data":[{"id":...}]}`, `{"models":[{"name":...}]}`, `["id", ...]`.
  /// Never throws; unparseable bodies yield an empty list.
  static List<String> parseModelIds(String body) {
    Object? decoded;
    try {
      decoded = jsonDecode(body);
    } catch (_) {
      return const [];
    }

    Iterable<Object?> entries;
    if (decoded is List) {
      entries = decoded;
    } else if (decoded is Map) {
      final data = decoded['data'] ?? decoded['models'];
      if (data is! List) return const [];
      entries = data;
    } else {
      return const [];
    }

    final ids = <String>{};
    for (final entry in entries) {
      String? id;
      if (entry is String) {
        id = entry;
      } else if (entry is Map) {
        id = (entry['id'] ?? entry['name'] ?? entry['model'])?.toString();
      }
      if (id != null && id.trim().isNotEmpty) {
        ids.add(id.trim());
      }
    }
    return ids.toList(growable: false);
  }
}
