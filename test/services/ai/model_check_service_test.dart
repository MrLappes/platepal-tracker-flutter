import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platepal_tracker/services/ai/model_advisor.dart';
import 'package:platepal_tracker/services/ai/model_check_service.dart';

void main() {
  test('reads the OpenAI data shape and finds a newer model', () async {
    final checked = <Uri>[];
    final service = ModelCheckService(
      httpClient: MockClient((request) async {
        checked.add(request.url);
        return http.Response(
          jsonEncode({
            'object': 'list',
            'data': [
              {'id': 'gpt-4o-mini'},
              {'id': 'gpt-5-mini'},
            ],
          }),
          200,
        );
      }),
    );

    final advice = await service.check(
      apiKey: 'sk-test-123456789012345678901234567890',
      configuredModel: 'gpt-4o-mini',
    );

    expect(checked.single.toString(), 'https://api.openai.com/v1/models');
    expect(advice.status, ModelCheckStatus.updateAvailable);
    expect(advice.best!.modelId, 'gpt-5-mini');
  });

  test('accepts the Ollama models/name shape', () async {
    final service = ModelCheckService(
      httpClient: MockClient((request) async {
        expect(request.url.toString(), 'https://ollama.example.com/v1/models');
        return http.Response(
          jsonEncode({
            'models': [
              {'name': 'llama3:latest'},
              {'name': 'qwen2.5:7b'},
            ],
          }),
          200,
        );
      }),
    );

    final advice = await service.check(
      apiKey: 'local-key',
      customBaseUrl: 'https://ollama.example.com',
      configuredModel: 'llama3',
    );

    // The ':latest' tag names the same model, so it is not retired.
    expect(advice.status, ModelCheckStatus.current);
  });

  test('accepts a bare list of ids', () async {
    final service = ModelCheckService(
      httpClient: MockClient(
        (_) async => http.Response(jsonEncode(['a-model', 'b-model']), 200),
      ),
    );
    final advice = await service.check(
      apiKey: 'key',
      configuredModel: 'a-model',
    );
    expect(advice.status, ModelCheckStatus.current);
  });

  test('maps a rejected key to an auth failure', () async {
    final service = ModelCheckService(
      httpClient: MockClient((_) async => http.Response('nope', 401)),
    );
    expect(
      () => service.check(apiKey: 'bad', configuredModel: 'gpt-4o'),
      throwsA(
        isA<ModelCheckException>().having(
          (e) => e.failure,
          'failure',
          ModelCheckFailure.auth,
        ),
      ),
    );
  });

  test('maps a server error and garbage body to server failure', () async {
    final failing = ModelCheckService(
      httpClient: MockClient((_) async => http.Response('down', 500)),
    );
    expect(
      () => failing.check(apiKey: 'key', configuredModel: 'gpt-4o'),
      throwsA(
        isA<ModelCheckException>().having(
          (e) => e.failure,
          'failure',
          ModelCheckFailure.server,
        ),
      ),
    );

    final garbage = ModelCheckService(
      httpClient: MockClient((_) async => http.Response('<html>', 200)),
    );
    expect(
      () => garbage.check(apiKey: 'key', configuredModel: 'gpt-4o'),
      throwsA(isA<ModelCheckException>()),
    );
  });

  test('rejects a plain http endpoint that is not local', () async {
    final service = ModelCheckService(
      httpClient: MockClient((_) async => http.Response('{}', 200)),
    );
    expect(
      () => service.check(
        apiKey: 'key',
        customBaseUrl: 'http://example.com',
        configuredModel: 'gpt-4o',
      ),
      throwsA(
        isA<ModelCheckException>().having(
          (e) => e.failure,
          'failure',
          ModelCheckFailure.server,
        ),
      ),
    );
  });

  test('parseModelIds ignores junk entries', () {
    expect(
      ModelCheckService.parseModelIds(
        jsonEncode({
          'data': [
            {'id': 'gpt-4o'},
            {'name': '  '},
            {'nope': true},
            42,
          ],
        }),
      ),
      ['gpt-4o'],
    );
  });
}
