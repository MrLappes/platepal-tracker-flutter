import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platepal_tracker/services/chat/openai_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../helpers/ai_consent_prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('managed mode requires a signed-in PlatePal account', () async {
    SharedPreferences.setMockInitialValues(aiConsentPrefs());
    var requested = false;
    final service = OpenAIService(
      httpClient: MockClient((_) async {
        requested = true;
        return http.Response('{}', 500);
      }),
    );

    await expectLater(
      service.activateManagedAi(),
      throwsA(
        isA<OpenAIServiceException>().having(
          (e) => e.failure,
          'failure',
          OpenAIFailure.auth,
        ),
      ),
    );
    expect(requested, isFalse);
    expect(await service.getIsManagedMode(), isFalse);
  });

  test('managed mode uses the account token, loads usage and enforces budget', () async {
    SharedPreferences.setMockInitialValues(aiConsentPrefs());
    const token = 'pptr_aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
    await SecureKeyStore.writeAccountToken(token);
    final requests = <http.Request>[];
    final service = OpenAIService(
      httpClient: MockClient((request) async {
        requests.add(request);
        if (request.url.path.endsWith('/usage')) {
          return http.Response(
            jsonEncode({
              'month': '2026-12',
              'limit_usd': 2.0,
              'used_usd': 0.25,
              'remaining_usd': 1.75,
              'request_count': 1,
              'resets_at': '2027-01-01T00:00:00Z',
              'default_model': 'google/gemini-3.5-flash-lite',
              'service_available': true,
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/chat/completions')) {
          return http.Response(
            jsonEncode({
              'error': {'message': 'Monthly free usage is used up.'},
            }),
            402,
          );
        }
        return http.Response('{}', 404);
      }),
    );

    final usage = await service.activateManagedAi();
    expect(await service.getIsManagedMode(), isTrue);
    expect(await service.isConfigured(), isTrue);
    expect(usage.remainingUsd, 1.75);
    expect(usage.defaultModel, 'google/gemini-3.5-flash-lite');
    expect(requests.first.url.toString(), '${OpenAIService.managedBaseUrl}/usage');
    expect(requests.first.headers['Authorization'], 'Bearer $token');
    expect(await SecureKeyStore.readAccountToken(), token);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('openai_ai_mode'), 'managed');

    await expectLater(
      service.sendChatRequest(
        messages: [
          {'role': 'user', 'content': 'hi'},
        ],
      ),
      throwsA(
        isA<OpenAIServiceException>().having(
          (e) => e.failure,
          'failure',
          OpenAIFailure.budget,
        ),
      ),
    );
    final chat = requests.last;
    expect(chat.url.toString(), '${OpenAIService.managedBaseUrl}/chat/completions');
    expect(chat.headers['Authorization'], 'Bearer $token');
    final body = jsonDecode(chat.body) as Map<String, dynamic>;
    expect(body['model'], 'auto');
    expect(OpenAIService.redactSecrets('failed with $token'), isNot(contains(token)));
  });

  test('BYOK mode remains the default when no managed mode was selected', () async {
    SharedPreferences.setMockInitialValues(aiConsentPrefs());
    final service = OpenAIService(
      httpClient: MockClient((_) async => http.Response('{}', 500)),
    );
    expect(await service.getIsManagedMode(), isFalse);
    expect(await service.isConfigured(), isFalse);
  });
}
