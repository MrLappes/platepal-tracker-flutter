import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/chat/openai_service.dart';
import 'package:platepal_tracker/services/integrity/play_integrity_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/ai_consent_prefs.dart';

class _FakeSource implements IntegrityTokenSource {
  final bodies = <String>[];
  String? token = 'tok-123';

  @override
  Future<String?> tokenFor(String requestBody) async {
    bodies.add(requestBody);
    return token;
  }

  @override
  Future<String?> tokenForBytes(List<int> requestBody) async => token;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  group('PlayIntegrityService', () {
    const channel = MethodChannel(PlayIntegrityService.channelName);
    final calls = <MethodCall>[];

    void handle(Future<Object?> Function(MethodCall) handler) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) {
            calls.add(call);
            return handler(call);
          });
    }

    setUp(calls.clear);
    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    test('binds the token to the SHA-256 hex of the UTF-8 body', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      handle((_) async => 'token-abc');
      final service = PlayIntegrityService(cloudProjectNumber: '123456789');
      const body = '{"email":"ä@example.com"}';

      expect(await service.tokenFor(body), 'token-abc');
      expect(calls.single.method, 'requestToken');
      final args = calls.single.arguments as Map;
      expect(args['cloudProjectNumber'], 123456789);
      expect(args['requestHash'], sha256.convert(utf8.encode(body)).toString());
      expect(args['requestHash'], PlayIntegrityService.requestHash(body));
    });

    test('binds a byte body to the SHA-256 of those bytes', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      handle((_) async => 'tok');
      final bytes = [0xff, 0xd8, 0x00, 0xfe];
      final token = await PlayIntegrityService(
        cloudProjectNumber: '1',
      ).tokenForBytes(bytes);
      expect(token, 'tok');
      expect(
        (calls.single.arguments as Map)['requestHash'],
        sha256.convert(bytes).toString(),
      );
    });

    test('is null without a project number or off Android', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      handle((_) async => 'token');
      expect(
        await PlayIntegrityService(cloudProjectNumber: '').tokenFor('x'),
        isNull,
      );
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(
        await PlayIntegrityService(cloudProjectNumber: '1').tokenFor('x'),
        isNull,
      );
      expect(calls, isEmpty);
    });

    test('is null when Play Integrity fails or is missing', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final service = PlayIntegrityService(cloudProjectNumber: '1');
      handle((_) async => throw PlatformException(code: 'INTEGRITY_ERROR'));
      expect(await service.tokenFor('x'), isNull);
      handle((_) async => '');
      expect(await service.tokenFor('x'), isNull);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      expect(await service.tokenFor('x'), isNull); // MissingPluginException
    });
  });

  group('requests', () {
    late _FakeSource source;
    late IntegrityTokenSource previous;

    setUp(() {
      SecureKeyStore.resetForTesting();
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues(aiConsentPrefs());
      source = _FakeSource();
      previous = PlayIntegrityService.instance;
      PlayIntegrityService.instance = source;
    });
    tearDown(() => PlayIntegrityService.instance = previous);

    test(
      'sign-in and registration send the token for the exact body',
      () async {
        final requests = <http.Request>[];
        final service = PlatePalAccountService(
          httpClient: MockClient((request) async {
            requests.add(request);
            return http.Response('{"error":{"message":"no"}}', 403);
          }),
        );
        await expectLater(
          service.login('a@example.com', 'password123'),
          throwsA(isA<PlatePalAccountException>()),
        );
        expect(requests.single.headers[integrityHeader], 'tok-123');
        expect(source.bodies.single, requests.single.body);
      },
    );

    test('no token means no header', () async {
      source.token = null;
      final requests = <http.Request>[];
      final service = PlatePalAccountService(
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response('{"error":{"message":"no"}}', 401);
        }),
      );
      await expectLater(
        service.login('a@example.com', 'password123'),
        throwsA(isA<PlatePalAccountException>()),
      );
      expect(requests.single.headers.containsKey(integrityHeader), isFalse);
    });

    test('other account calls never ask for a token', () async {
      final service = PlatePalAccountService(
        httpClient: MockClient((request) async => http.Response('{}', 500)),
      );
      await service.fetchAccount();
      expect(source.bodies, isEmpty);
    });

    test('managed chat sends the token, own-key chat never does', () async {
      const token = 'pptr_aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
      await SecureKeyStore.writeAccountToken(token);
      final requests = <http.Request>[];
      final service = OpenAIService(
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'role': 'assistant', 'content': 'hi'},
                },
              ],
            }),
            200,
          );
        }),
      );
      await service.setIsManagedMode(true);
      try {
        await service.sendChatRequest(
          messages: [
            {'role': 'user', 'content': 'hi'},
          ],
        );
      } catch (_) {}
      final chat = requests.where(
        (r) => r.url.path.endsWith('/chat/completions'),
      );
      expect(chat, isNotEmpty);
      expect(chat.first.headers[integrityHeader], 'tok-123');
      expect(source.bodies.first, chat.first.body);

      source.bodies.clear();
      requests.clear();
      await service.setIsManagedMode(false);
      await SecureKeyStore.writeApiKey('sk-test-key');
      try {
        await service.sendChatRequest(
          messages: [
            {'role': 'user', 'content': 'hi'},
          ],
        );
      } catch (_) {}
      expect(source.bodies, isEmpty);
      for (final r in requests) {
        expect(r.headers.containsKey(integrityHeader), isFalse);
      }
    });
  });
}
