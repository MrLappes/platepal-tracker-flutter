import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/services/ai/model_advisor.dart';

void main() {
  ModelAdvice evaluate(String configured, List<String> available) =>
      ModelAdvisor.evaluate(
        configuredModel: configured,
        availableModels: available,
      );

  test('suggests a newer model in the same tier', () {
    final advice = evaluate('gpt-4o-mini', [
      'gpt-4o-mini',
      'gpt-5-mini',
      'gpt-4.1-mini',
    ]);
    expect(advice.status, ModelCheckStatus.updateAvailable);
    expect(advice.best!.modelId, 'gpt-5-mini');
    expect(advice.best!.newerGeneration, isTrue);
    expect(advice.best!.smallerTier, isFalse);
  });

  test('suggests a cheaper tier of the same generation', () {
    final advice = evaluate('gpt-5', ['gpt-5', 'gpt-5-mini', 'gpt-5-nano']);
    expect(advice.hasUpdate, isTrue);
    expect(advice.best!.modelId, 'gpt-5-mini');
    expect(advice.suggestions.map((s) => s.modelId), contains('gpt-5-nano'));
    expect(advice.best!.smallerTier, isTrue);
    expect(advice.best!.newerGeneration, isFalse);
  });

  test('a newer but bigger tier is not suggested', () {
    final advice = evaluate('gpt-4o-mini', ['gpt-4o-mini', 'gpt-5-pro']);
    expect(advice.status, ModelCheckStatus.current);
    expect(advice.suggestions, isEmpty);
  });

  test('an older generation is never suggested', () {
    final advice = evaluate('gpt-4o', ['gpt-4o', 'gpt-3.5-turbo']);
    expect(advice.status, ModelCheckStatus.current);
  });

  test('reports a retired model with the best replacement', () {
    final advice = evaluate('gpt-4-turbo', ['gpt-5', 'gpt-5-mini']);
    expect(advice.isRetired, isTrue);
    expect(advice.best!.modelId, 'gpt-5');
  });

  test('retired without any candidate still reports retired', () {
    final advice = evaluate('gpt-4o', ['claude-3-5-sonnet']);
    expect(advice.isRetired, isTrue);
    expect(advice.suggestions, isEmpty);
  });

  test('model from another vendor is not offered as replacement', () {
    final advice = evaluate('gpt-4o', [
      'gpt-4o',
      'claude-3-5-sonnet',
      'gemini-2.0-flash',
    ]);
    expect(advice.status, ModelCheckStatus.current);
  });

  test('preview and non-chat models are ignored', () {
    final advice = evaluate('gpt-4o-mini', [
      'gpt-4o-mini',
      'gpt-5-mini-preview',
      'gpt-5-mini',
      'text-embedding-3-small',
      'gpt-image-1',
    ]);
    expect(advice.best!.modelId, 'gpt-5-mini');
  });

  test('version components compare numerically (5.0 < 5.1)', () {
    final advice = evaluate('gpt-5', ['gpt-5', 'gpt-5.1']);
    expect(advice.best!.modelId, 'gpt-5.1');
  });

  test('provider prefixes and tags are the same model', () {
    expect(
      evaluate('openai/gpt-4o', ['gpt-4o']).status,
      ModelCheckStatus.current,
    );
    expect(
      evaluate('gpt-4o', ['gpt-4o:latest']).status,
      ModelCheckStatus.current,
    );
  });

  test('dated snapshots are treated as the same generation', () {
    final advice = evaluate('gpt-4o', [
      'gpt-4o-2024-08-06',
      'gpt-4o',
    ]);
    expect(advice.status, ModelCheckStatus.current);
  });

  test('works for non-OpenAI OpenAI-compatible APIs', () {
    final advice = evaluate('deepseek-chat', [
      'deepseek-chat',
      'deepseek-reasoner',
    ]);
    expect(advice.status, ModelCheckStatus.current);
  });

  test('returns unknown for an id it cannot parse', () {
    final advice = evaluate('12345', ['12345']);
    expect(advice.status, ModelCheckStatus.unknown);
  });

  test('suggestions are sorted by generation then tier', () {
    final advice = evaluate('gpt-4o', [
      'gpt-4o',
      'gpt-4.1',
      'gpt-5',
      'gpt-5.1',
      'gpt-5-mini',
    ]);
    expect(
      advice.suggestions.map((s) => s.modelId).toList(),
      ['gpt-5.1', 'gpt-5', 'gpt-5-mini'],
    );
  });
}
