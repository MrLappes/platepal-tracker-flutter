import 'dart:convert';

import '../chat/openai_service.dart';
import 'ai_consent_service.dart';

/// Estimated nutrition of a whole dish (for the servings it was asked for).
class DishNutritionEstimate {
  const DishNutritionEstimate({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });

  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
}

/// Reasons an estimate could not be produced.
enum DishNutritionFailure { notConfigured, invalidAnswer, failed }

class DishNutritionException implements Exception {
  const DishNutritionException(this.failure);

  final DishNutritionFailure failure;

  @override
  String toString() => 'DishNutritionException(${failure.name})';
}

/// Parses the model's JSON answer; null unless every value is a plausible
/// non-negative number.
DishNutritionEstimate? parseDishNutrition(String content) {
  Map<String, dynamic>? map;
  final trimmed = content.trim();
  try {
    final decoded = jsonDecode(trimmed);
    if (decoded is Map<String, dynamic>) map = decoded;
  } catch (_) {
    final start = trimmed.indexOf('{');
    final end = trimmed.lastIndexOf('}');
    if (start != -1 && end > start) {
      try {
        final decoded = jsonDecode(trimmed.substring(start, end + 1));
        if (decoded is Map<String, dynamic>) map = decoded;
      } catch (_) {}
    }
  }
  if (map == null) return null;
  double? value(String key, double max) {
    final raw = map![key];
    if (raw is! num || !raw.isFinite || raw < 0 || raw > max) return null;
    return raw.toDouble();
  }

  final calories = value('calories', 20000);
  final protein = value('protein_g', 2000);
  final carbs = value('carbs_g', 3000);
  final fat = value('fat_g', 2000);
  final fiber = value('fiber_g', 500);
  if (calories == null ||
      protein == null ||
      carbs == null ||
      fat == null ||
      fiber == null) {
    return null;
  }
  return DishNutritionEstimate(
    calories: calories,
    protein: protein,
    carbs: carbs,
    fat: fat,
    fiber: fiber,
  );
}

/// Estimates calories and macros of a dish that came without nutrition
/// (e.g. from PlatePal) with the AI the app already uses for the chat:
/// [OpenAIService.sendChatRequest], so the consent check, managed backend or
/// own key and the usage limits apply unchanged. Only runs when the user taps.
class DishNutritionEstimator {
  DishNutritionEstimator({OpenAIService? openAIService})
    : _openAI = openAIService ?? OpenAIService();

  final OpenAIService _openAI;

  Future<bool> isConfigured() => _openAI.isConfigured();

  Future<AiMode> mode() async =>
      await _openAI.getIsManagedMode() ? AiMode.managed : AiMode.byok;

  Future<bool> hasConsent() async => AiConsentService.hasConsent(await mode());

  /// Throws [AiConsentRequiredException] without consent and
  /// [DishNutritionException] otherwise.
  Future<DishNutritionEstimate> estimate({
    required String name,
    String? description,
    required List<String> ingredients,
    required double servings,
  }) async {
    if (!await _openAI.isConfigured()) {
      throw const DishNutritionException(DishNutritionFailure.notConfigured);
    }
    final prompt = jsonEncode({
      'name': name,
      if (description != null && description.isNotEmpty)
        'description': description,
      'ingredients': ingredients,
      'servings': servings,
    });
    final String content;
    try {
      final response = await _openAI.sendChatRequest(
        messages: [
          {
            'role': 'system',
            'content':
                'You estimate the nutrition of a home-cooked dish from its '
                'name, description and ingredient names (no amounts are '
                'known; assume typical home portions). Output ONLY a JSON '
                'object, no markdown, with numbers for the WHOLE dish, i.e. '
                'for the given number of servings together: '
                '{"calories": kcal, "protein_g": g, "carbs_g": g, '
                '"fat_g": g, "fiber_g": g}. Prefer conservative estimates.',
          },
          {'role': 'user', 'content': prompt},
        ],
        temperature: 0.2,
        maxTokens: 200,
      );
      content = response.choices.first.message.content ?? '';
    } on AiConsentRequiredException {
      rethrow;
    } catch (_) {
      throw const DishNutritionException(DishNutritionFailure.failed);
    }
    final estimate = parseDishNutrition(content);
    if (estimate == null) {
      throw const DishNutritionException(DishNutritionFailure.invalidAnswer);
    }
    return estimate;
  }
}
