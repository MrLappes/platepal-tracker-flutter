import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platepal_tracker/models/chat_message.dart';
import 'package:platepal_tracker/services/ai/ai_consent_service.dart';
import 'package:platepal_tracker/services/chat/openai_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/ai_consent_prefs.dart';

const _okBody = {
  'id': 'c1',
  'object': 'chat.completion',
  'created': 1,
  'model': 'google/gemini-test',
  'choices': [
    {
      'index': 0,
      'message': {'role': 'assistant', 'content': 'hello'},
      'finish_reason': 'stop',
    },
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('AiConsentService', () {
    test('has no consent by default', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await AiConsentService.hasConsent(AiMode.managed), isFalse);
      expect(await AiConsentService.hasConsent(AiMode.byok), isFalse);
    });

    test('grant stores version, timestamp and mode separately', () async {
      SharedPreferences.setMockInitialValues({});
      await AiConsentService.grant(
        AiMode.managed,
        now: DateTime.utc(2026, 12, 19, 8),
      );
      expect(await AiConsentService.hasConsent(AiMode.managed), isTrue);
      expect(await AiConsentService.hasConsent(AiMode.byok), isFalse);
      final record = await AiConsentService.read(AiMode.managed);
      expect(record!.version, '2026-12-19');
      expect(record.acceptedAt.toUtc(), DateTime.utc(2026, 12, 19, 8));
    });

    test('an older consent version is asked again', () async {
      SharedPreferences.setMockInitialValues({
        'ai_consent_version_byok': '2025-01-01',
        'ai_consent_at_byok': '2025-01-01T00:00:00.000Z',
      });
      expect(await AiConsentService.hasConsent(AiMode.byok), isFalse);
    });

    test('withdrawAll removes every consent', () async {
      SharedPreferences.setMockInitialValues(aiConsentPrefs());
      await AiConsentService.withdrawAll();
      expect(await AiConsentService.hasConsent(AiMode.managed), isFalse);
      expect(await AiConsentService.hasConsent(AiMode.byok), isFalse);
    });
  });

  group('OpenAIService consent gate', () {
    test('own key: no request leaves the device without consent', () async {
      SharedPreferences.setMockInitialValues({'openai_api_key': 'sk-test'});
      var requests = 0;
      final service = OpenAIService(
        httpClient: MockClient((_) async {
          requests++;
          return http.Response(jsonEncode(_okBody), 200);
        }),
      );
      await SecureKeyStore.writeApiKey('sk-test');

      await expectLater(
        service.sendMessage('hi'),
        throwsA(isA<AiConsentRequiredException>()),
      );
      await expectLater(
        service.sendChatRequest(
          messages: [
            {'role': 'user', 'content': 'hi'},
          ],
        ),
        throwsA(
          isA<AiConsentRequiredException>().having(
            (e) => e.mode,
            'mode',
            AiMode.byok,
          ),
        ),
      );
      expect(requests, 0);
      expect(service.lastErrorKind, ChatErrorKind.consentRequired);
    });

    test('managed mode needs its own consent', () async {
      SharedPreferences.setMockInitialValues({
        ...aiConsentPrefs(),
        'openai_ai_mode': 'managed',
      });
      await AiConsentService.withdrawAll();
      await AiConsentService.grant(AiMode.byok); // other mode does not count
      await SecureKeyStore.writeAccountToken('pptr_x');
      final service = OpenAIService(
        httpClient: MockClient((_) async => http.Response('{}', 200)),
      );
      await expectLater(
        service.sendMessage('hi'),
        throwsA(
          isA<AiConsentRequiredException>().having(
            (e) => e.mode,
            'mode',
            AiMode.managed,
          ),
        ),
      );
    });
  });

  group('request id capture', () {
    Future<OpenAIService> managed(http.Response Function() respond) async {
      SharedPreferences.setMockInitialValues({
        ...aiConsentPrefs(),
        'openai_ai_mode': 'managed',
      });
      await SecureKeyStore.writeAccountToken('pptr_x');
      return OpenAIService(httpClient: MockClient((_) async => respond()));
    }

    test('sendMessage keeps X-PlatePal-Request-Id and the model', () async {
      final service = await managed(
        () => http.Response(
          jsonEncode(_okBody),
          200,
          headers: {'x-platepal-request-id': 'req_abc'},
        ),
      );
      expect(await service.sendMessage('hi'), 'hello');
      expect(service.lastRequestId, 'req_abc');
      expect(service.lastModel, 'google/gemini-test');
    });

    test('sendChatRequest keeps X-PlatePal-Request-Id', () async {
      final service = await managed(
        () => http.Response(
          jsonEncode(_okBody),
          200,
          headers: {'X-PlatePal-Request-Id': 'req_def'},
        ),
      );
      await service.sendChatRequest(
        messages: [
          {'role': 'user', 'content': 'hi'},
        ],
      );
      expect(service.lastRequestId, 'req_def');
    });

    test('a response without the header clears the previous id', () async {
      var withHeader = true;
      final service = await managed(
        () => http.Response(
          jsonEncode(_okBody),
          200,
          headers: withHeader ? {'x-platepal-request-id': 'req_1'} : {},
        ),
      );
      await service.sendMessage('hi');
      withHeader = false;
      await service.sendMessage('hi');
      expect(service.lastRequestId, isNull);
    });

    test('403 platepal_email_unverified is a typed failure', () async {
      final service = await managed(
        () => http.Response(
          jsonEncode({
            'error': {
              'message': 'Verify your email',
              'code': 'platepal_email_unverified',
              'type': 'forbidden',
            },
          }),
          403,
        ),
      );
      await expectLater(
        service.sendMessage('hi'),
        throwsA(
          isA<OpenAIServiceException>().having(
            (e) => e.failure,
            'failure',
            OpenAIFailure.emailUnverified,
          ),
        ),
      );
      expect(service.lastErrorKind, ChatErrorKind.emailUnverified);
    });

    test('plain 403 stays an auth failure', () async {
      final service = await managed(() => http.Response('{}', 403));
      await expectLater(
        service.sendMessage('hi'),
        throwsA(
          isA<OpenAIServiceException>().having(
            (e) => e.failure,
            'failure',
            OpenAIFailure.auth,
          ),
        ),
      );
    });
  });

  group('ChatMessage persistence', () {
    test('requestId and model round-trip', () {
      final message = ChatMessage(
        id: '1',
        content: 'x',
        sender: MessageSender.assistant,
        timestamp: DateTime(2026),
        requestId: 'req_1',
        model: 'm',
      );
      final copy = ChatMessage.fromJson(
        jsonDecode(jsonEncode(message.toJson())) as Map<String, dynamic>,
      );
      expect(copy.requestId, 'req_1');
      expect(copy.model, 'm');
    });

    test('history saved before request ids still loads', () {
      final copy = ChatMessage.fromJson({
        'id': '1',
        'content': 'x',
        'sender': 'assistant',
        'timestamp': '2026-01-01T00:00:00.000',
        'status': 'sent',
      });
      expect(copy.requestId, isNull);
      expect(copy.model, isNull);
    });
  });
}
