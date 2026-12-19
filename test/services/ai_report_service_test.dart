import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platepal_tracker/services/ai/ai_report_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';

AiReportService _service(http.Client client, {String? token = 'pptr_x'}) =>
    AiReportService(
      httpClient: client,
      tokenReader: () async => token,
      appVersionReader: () async => '1.18.0+32',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('posts the contract payload with bearer token', () async {
    late http.Request seen;
    final service = _service(
      MockClient((request) async {
        seen = request;
        return http.Response(jsonEncode({'id': 'rep_1'}), 201);
      }),
    );
    final id = await service.submit(
      category: AiReportCategory.harmfulAdvice,
      requestId: 'req_1',
      model: 'google/x',
      comment: 'bad',
      messageText: 'answer',
      includeText: true,
      locale: 'de',
    );
    expect(id, 'rep_1');
    expect(seen.url.path, endsWith('/ai/report'));
    expect(seen.headers['Authorization'], 'Bearer pptr_x');
    expect(jsonDecode(seen.body), {
      'request_id': 'req_1',
      'model': 'google/x',
      'category': 'harmful_advice',
      'comment': 'bad',
      'message_excerpt': 'answer',
      'app_version': '1.18.0+32',
      'locale': 'de',
    });
  });

  test('answer text is only sent when included, and clipped', () async {
    final service = _service(MockClient((_) async => http.Response('{}', 201)));
    final off = await service.buildPayload(
      category: AiReportCategory.other,
      messageText: 'secret',
    );
    expect(off['message_excerpt'], isNull);
    final on = await service.buildPayload(
      category: AiReportCategory.other,
      messageText: 'a' * 5000,
      includeText: true,
      comment: 'c' * 3000,
    );
    expect((on['message_excerpt'] as String).length, 2000);
    expect((on['comment'] as String).length, 1000);
  });

  test('maps rate limit and auth errors', () async {
    Future<AiReportFailure> failure(int status) async {
      final service = _service(
        MockClient((_) async => http.Response('{}', status)),
      );
      try {
        await service.submit(category: AiReportCategory.other);
      } on AiReportException catch (e) {
        return e.failure;
      }
      fail('expected AiReportException');
    }

    expect(await failure(429), AiReportFailure.rateLimited);
    expect(await failure(401), AiReportFailure.unauthorized);
    expect(await failure(500), AiReportFailure.server);
  });

  test('without a session the report cannot go to the server', () async {
    final service = _service(
      MockClient((_) async => http.Response('{}', 201)),
      token: null,
    );
    expect(await service.canReportViaServer(managedMode: true), isFalse);
    expect(
      await _service(
        MockClient((_) async => http.Response('{}', 201)),
      ).canReportViaServer(managedMode: false),
      isFalse,
    );
    await expectLater(
      service.submit(category: AiReportCategory.other),
      throwsA(isA<AiReportException>()),
    );
  });

  test('builds a prefilled mailto for own-key mode', () async {
    final service = _service(MockClient((_) async => http.Response('{}', 201)));
    final uri = await service.buildMailUri(
      subject: 'PlatePal AI report',
      categoryLabel: 'Offensive content',
      commentLabel: 'Comment',
      textLabel: 'Answer text',
      comment: 'rude',
      messageText: 'the answer',
      includeText: true,
      locale: 'en',
    );
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'mike.busam@plate-pal.de');
    expect(uri.queryParameters['subject'], 'PlatePal AI report');
    final body = uri.queryParameters['body']!;
    expect(body, contains('Offensive content'));
    expect(body, contains('rude'));
    expect(body, contains('the answer'));
    expect(body, contains('1.18.0+32'));
  });
}
