import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../utils/image_utils.dart';
import '../ai/ai_consent_service.dart';
import 'openai_service.dart';

/// One ingredient of a meal as the food photo model names it. The values are
/// for [grams], not per 100 g.
class FoodPhotoIngredient {
  const FoodPhotoIngredient({
    required this.id,
    required this.names,
    required this.grams,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.confidence,
  });

  final String id;

  /// Names by language code (`en`, `de`, `es`).
  final Map<String, String> names;
  final double grams;
  final double kcal;
  final double protein;
  final double carbs;
  final double fat;
  final double? confidence;

  /// The name in [languageCode], else English, else any, else the id.
  String nameFor(String languageCode) {
    for (final key in [languageCode, 'en', ...names.keys]) {
      final name = names[key];
      if (name != null && name.trim().isNotEmpty) return name.trim();
    }
    return id.replaceAll('_', ' ');
  }
}

/// What the food photo model found on a photo: ingredients with their
/// grams, calories and macros, and the totals of the response.
class FoodPhotoAnalysis {
  const FoodPhotoAnalysis({
    required this.model,
    required this.ingredients,
    required this.totalGrams,
    required this.totalKcal,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
  });

  final String model;
  final List<FoodPhotoIngredient> ingredients;
  final double totalGrams;
  final double totalKcal;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;

  /// Sums may differ from the totals by rounding, but by less than this.
  static const double _roundingTolerance = 1.0;

  /// The analysis in [json], or null unless it is a recognised meal with
  /// usable numbers: not recognised, malformed, negative, non-finite, no
  /// grams, or totals that are not the sums of the ingredients all count as
  /// "not available".
  static FoodPhotoAnalysis? tryParse(Object? json) {
    try {
      return _parse(json);
    } catch (_) {
      return null;
    }
  }

  static double? _number(Object? value, {bool positive = false}) {
    if (value is! num) return null;
    final number = value.toDouble();
    if (!number.isFinite || number < 0) return null;
    if (positive && number <= 0) return null;
    return number;
  }

  static FoodPhotoAnalysis? _parse(Object? json) {
    if (json is! Map || json['recognized'] != true) return null;
    final rawIngredients = json['ingredients'];
    final rawTotals = json['totals'];
    if (rawIngredients is! List ||
        rawIngredients.isEmpty ||
        rawTotals is! Map) {
      return null;
    }
    final ingredients = <FoodPhotoIngredient>[];
    for (final raw in rawIngredients) {
      if (raw is! Map) return null;
      final id = raw['id'];
      final grams = _number(raw['grams'], positive: true);
      final kcal = _number(raw['kcal']);
      final protein = _number(raw['protein_g']);
      final carbs = _number(raw['carb_g']);
      final fat = _number(raw['fat_g']);
      if (id is! String ||
          id.trim().isEmpty ||
          grams == null ||
          kcal == null ||
          protein == null ||
          carbs == null ||
          fat == null) {
        return null;
      }
      final confidence = raw['confidence'];
      final rawNames = raw['name'];
      ingredients.add(
        FoodPhotoIngredient(
          id: id.trim(),
          names: {
            if (rawNames is Map)
              for (final entry in rawNames.entries)
                if (entry.key is String && entry.value is String)
                  entry.key as String: entry.value as String,
          },
          grams: grams,
          kcal: kcal,
          protein: protein,
          carbs: carbs,
          fat: fat,
          confidence:
              confidence is num && confidence.isFinite
                  ? confidence.toDouble()
                  : null,
        ),
      );
    }
    final totalGrams = _number(rawTotals['grams'], positive: true);
    final totalKcal = _number(rawTotals['kcal']);
    final totalProtein = _number(rawTotals['protein_g']);
    final totalCarbs = _number(rawTotals['carb_g']);
    final totalFat = _number(rawTotals['fat_g']);
    if (totalGrams == null ||
        totalKcal == null ||
        totalProtein == null ||
        totalCarbs == null ||
        totalFat == null) {
      return null;
    }
    final sumGrams = ingredients.fold(0.0, (sum, i) => sum + i.grams);
    final sumKcal = ingredients.fold(0.0, (sum, i) => sum + i.kcal);
    if ((sumGrams - totalGrams).abs() > _roundingTolerance ||
        (sumKcal - totalKcal).abs() > _roundingTolerance) {
      return null;
    }
    final model = json['model'];
    return FoodPhotoAnalysis(
      model: model is String && model.trim().isNotEmpty
          ? model.trim()
          : 'food-photo',
      ingredients: ingredients,
      totalGrams: totalGrams,
      totalKcal: totalKcal,
      totalProtein: totalProtein,
      totalCarbs: totalCarbs,
      totalFat: totalFat,
    );
  }
}

/// Client of `POST /v1/food-photo`: the specialised food photo model of the
/// managed PlatePal AI. Every failure is "not available" (null), so the chat
/// goes on exactly as without it.
class FoodPhotoService {
  FoodPhotoService({required OpenAIService openaiService})
    : _openai = openaiService;

  static const String path = '/food-photo';
  static const Duration timeout = Duration(seconds: 30);

  final OpenAIService _openai;

  /// Sends the photo at [imagePath] and returns what the model found, or
  /// null when it found nothing, the answer is unusable, or anything went
  /// wrong (no consent, no account, offline, a server error, a timeout).
  /// Neither the photo nor the token is ever logged.
  Future<FoodPhotoAnalysis?> analyze(String imagePath) async {
    try {
      await AiConsentService.requireConsent(AiMode.managed);
      final image = await foodPhotoDataUrl(imagePath);
      final response = await _openai.postManagedJson(path, {
        'image': image,
      }, timeout: timeout);
      if (response.statusCode != 200) {
        debugPrint('🍽️ FoodPhotoService: unavailable (${response.statusCode})');
        return null;
      }
      return FoodPhotoAnalysis.tryParse(jsonDecode(response.body));
    } catch (e) {
      debugPrint('🍽️ FoodPhotoService: unavailable (${e.runtimeType})');
      return null;
    }
  }
}
