import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/ai/ai_consent_sheet.dart';
import 'package:platepal_tracker/components/ai/report_ai_sheet.dart';
import 'package:platepal_tracker/components/chat/message_bubble.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/chat_message.dart';
import 'package:platepal_tracker/screens/chat_screen.dart';
import 'package:platepal_tracker/services/ai/ai_consent_service.dart';
import 'package:platepal_tracker/services/ai/ai_report_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: home,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> bigScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('consent sheet', () {
    Future<bool?> open(WidgetTester tester, AiMode mode) async {
      bool? result;
      await tester.pumpWidget(
        _app(
          Builder(
            builder:
                (context) => Scaffold(
                  body: TextButton(
                    onPressed: () async {
                      result = await showAiConsentSheet(context, mode: mode);
                    },
                    child: const Text('open'),
                  ),
                ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('managed mode requires the age checkbox', (tester) async {
      await bigScreen(tester);
      await open(tester, AiMode.managed);
      expect(find.text('What is sent'), findsOneWidget);
      expect(find.textContaining('Hostinger'), findsOneWidget);
      expect(find.textContaining('data collection: deny'), findsOneWidget);

      final accept = find.widgetWithText(FilledButton, 'Agree and continue');
      expect(tester.widget<FilledButton>(accept).onPressed, isNull);

      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(tester.widget<FilledButton>(accept).onPressed, isNotNull);

      await tester.tap(accept);
      await tester.pumpAndSettle();
      expect(await AiConsentService.hasConsent(AiMode.managed), isTrue);
      expect(await AiConsentService.hasConsent(AiMode.byok), isFalse);
    });

    testWidgets('own key mode has no age checkbox and says it is direct', (
      tester,
    ) async {
      await bigScreen(tester);
      await open(tester, AiMode.byok);
      expect(find.byType(Checkbox), findsNothing);
      expect(find.textContaining('Straight from your phone'), findsOneWidget);
      await tester.tap(find.text('Agree and continue'));
      await tester.pumpAndSettle();
      expect(await AiConsentService.hasConsent(AiMode.byok), isTrue);
    });

    testWidgets('Not now stores nothing', (tester) async {
      await bigScreen(tester);
      await open(tester, AiMode.managed);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(await AiConsentService.hasConsent(AiMode.managed), isFalse);
    });
  });

  testWidgets('chat stays locked until consent, then opens the sheet', (
    tester,
  ) async {
    await bigScreen(tester);
    SharedPreferences.setMockInitialValues({'openai_api_key': 'sk-test'});
    await SecureKeyStore.writeApiKey('sk-test');
    await tester.pumpWidget(_app(const ChatScreen()));
    await tester.pumpAndSettle();

    expect(find.text('AI is switched off'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Review and agree'));
    await tester.pumpAndSettle();
    expect(find.text('Before you chat with the AI'), findsOneWidget);

    await tester.tap(find.text('Agree and continue'));
    await tester.pumpAndSettle();
    expect(find.text('AI is switched off'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
    expect(
      find.text('AI can make mistakes. Not medical advice.'),
      findsOneWidget,
    );
  });

  group('AI answers', () {
    ChatMessage answer({String? requestId}) => ChatMessage(
      id: 'a1',
      content: 'Eat 3000 kcal of rice',
      sender: MessageSender.assistant,
      timestamp: DateTime(2026, 12, 19),
      requestId: requestId,
      model: 'google/gemini-test',
    );

    testWidgets('assistant bubbles carry the label and a report flag', (
      tester,
    ) async {
      await bigScreen(tester);
      await tester.pumpWidget(
        _app(Scaffold(body: MessageBubble(message: answer()))),
      );
      expect(
        find.text('AI-generated · may be inaccurate · not medical advice'),
        findsOneWidget,
      );
      expect(find.byTooltip('Report this answer'), findsOneWidget);
      expect(find.byTooltip('About AI answers'), findsOneWidget);
    });

    testWidgets('user bubbles have no AI label', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: MessageBubble(
              message: ChatMessage(
                id: 'u',
                content: 'hi',
                sender: MessageSender.user,
                timestamp: DateTime(2026),
              ),
            ),
          ),
        ),
      );
      expect(find.byTooltip('Report this answer'), findsNothing);
    });

    testWidgets('managed report posts request id and thanks the user', (
      tester,
    ) async {
      await bigScreen(tester);
      late http.Request sent;
      final service = AiReportService(
        httpClient: MockClient((request) async {
          sent = request;
          return http.Response(jsonEncode({'id': 'rep_1'}), 201);
        }),
        tokenReader: () async => 'pptr_x',
        appVersionReader: () async => '1.18.0+32',
      );
      await tester.pumpWidget(
        _app(
          Builder(
            builder:
                (context) => Scaffold(
                  body: TextButton(
                    onPressed:
                        () => showReportAiSheet(
                          context,
                          messageText: 'Eat 3000 kcal of rice',
                          requestId: 'req_9',
                          model: 'google/gemini-test',
                          service: service,
                          managedModeReader: () async => true,
                        ),
                    child: const Text('open'),
                  ),
                ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final send = find.widgetWithText(FilledButton, 'Send report');
      expect(tester.widget<FilledButton>(send).onPressed, isNull);

      await tester.tap(find.text('Harmful or unsafe advice'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'dangerous');
      await tester.tap(send);
      await tester.pumpAndSettle();

      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['request_id'], 'req_9');
      expect(body['category'], 'harmful_advice');
      expect(body['comment'], 'dangerous');
      expect(body['message_excerpt'], isNull); // toggle off by default
      expect(
        find.text('Thanks, report sent. It really helps!'),
        findsOneWidget,
      );
    });

    testWidgets('server errors offer the email fallback', (tester) async {
      await bigScreen(tester);
      final service = AiReportService(
        httpClient: MockClient((_) async => http.Response('{}', 429)),
        tokenReader: () async => 'pptr_x',
        appVersionReader: () async => null,
      );
      await tester.pumpWidget(
        _app(
          Builder(
            builder:
                (context) => Scaffold(
                  body: TextButton(
                    onPressed:
                        () => showReportAiSheet(
                          context,
                          messageText: 'x',
                          service: service,
                          managedModeReader: () async => true,
                        ),
                    child: const Text('open'),
                  ),
                ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Other'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Send report'));
      await tester.pumpAndSettle();
      expect(find.textContaining('a lot of reports'), findsOneWidget);
      expect(find.text('Send by email instead'), findsOneWidget);
    });

    testWidgets('own-key mode writes an email instead of calling the API', (
      tester,
    ) async {
      await bigScreen(tester);
      var apiCalls = 0;
      final service = AiReportService(
        httpClient: MockClient((_) async {
          apiCalls++;
          return http.Response('{}', 201);
        }),
        tokenReader: () async => null,
        appVersionReader: () async => null,
      );
      await tester.pumpWidget(
        _app(
          Builder(
            builder:
                (context) => Scaffold(
                  body: TextButton(
                    onPressed:
                        () => showReportAiSheet(
                          context,
                          messageText: 'x',
                          service: service,
                          managedModeReader: () async => false,
                        ),
                    child: const Text('open'),
                  ),
                ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(FilledButton, 'Write email'), findsOneWidget);
      expect(apiCalls, 0);
    });
  });
}
