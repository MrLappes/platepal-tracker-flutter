import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/screens/settings/account_screen.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _usage = {
  'month': '2026-12',
  'limit_usd': 2.0,
  'used_usd': 0.0,
  'remaining_usd': 2.0,
  'request_count': 0,
  'resets_at': '2027-01-01T00:00:00Z',
  'default_model': 'm',
  'service_available': true,
};

Widget _app(PlatePalAccountService service) => MaterialApp(
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: AccountScreen(accountService: service),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    await SecureKeyStore.writeAccountToken('pptr_x');
  });

  Future<void> bigScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  MockClient server({required bool verified, List<http.Request>? log}) =>
      MockClient((request) async {
        log?.add(request);
        final path = request.url.path;
        if (path.endsWith('/auth/me')) {
          return http.Response(
            jsonEncode({
              'account': {
                'email': 'ada@example.com',
                'plan': 'free',
                'email_verified': verified,
              },
              'usage': _usage,
            }),
            200,
          );
        }
        if (path.endsWith('/auth/verify-email/request')) {
          return http.Response(jsonEncode({'sent': true}), 200);
        }
        if (path.endsWith('/auth/verify-email')) {
          final code = (jsonDecode(request.body) as Map)['code'];
          return code == '123456'
              ? http.Response(jsonEncode({'email_verified': true}), 200)
              : http.Response(
                jsonEncode({
                  'error': {
                    'message': 'bad',
                    'code': 'platepal_invalid_code',
                    'type': 'x',
                  },
                }),
                400,
              );
        }
        return http.Response('{}', 404);
      });

  testWidgets('verified account shows the verified state', (tester) async {
    await bigScreen(tester);
    await tester.pumpWidget(
      _app(PlatePalAccountService(httpClient: server(verified: true))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Email verified'), findsOneWidget);
    expect(find.text('Confirm your email'), findsNothing);
  });

  testWidgets('unverified account shows banner with resend and code', (
    tester,
  ) async {
    await bigScreen(tester);
    final log = <http.Request>[];
    await tester.pumpWidget(
      _app(
        PlatePalAccountService(httpClient: server(verified: false, log: log)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Confirm your email'), findsOneWidget);
    expect(find.text('Email verified'), findsNothing);

    await tester.tap(find.text('Resend email'));
    await tester.pumpAndSettle();
    expect(
      log.any((r) => r.url.path.endsWith('/auth/verify-email/request')),
      isTrue,
    );
    expect(find.text('Email sent. Check your inbox.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // let the snackbar expire

    await tester.tap(find.widgetWithText(FilledButton, 'Enter code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '12');
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
    await tester.pumpAndSettle();
    expect(find.textContaining("didn't work"), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final verify = log.lastWhere(
      (r) => r.method == 'POST' && r.url.path.endsWith('/auth/verify-email'),
    );
    expect(jsonDecode(verify.body), {'code': '123456'});
    expect(find.text("Email confirmed. You're all set!"), findsOneWidget);
  });

  testWidgets('signed-in account offers export and web deletion', (
    tester,
  ) async {
    await bigScreen(tester);
    await tester.pumpWidget(
      _app(PlatePalAccountService(httpClient: server(verified: true))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Export my account data'), findsOneWidget);
    expect(find.text('Delete account on the web'), findsOneWidget);
  });

  testWidgets('registration needs terms and age boxes and sends them', (
    tester,
  ) async {
    await bigScreen(tester);
    await SecureKeyStore.deleteAccountToken();
    Map<String, dynamic>? registerBody;
    final service = PlatePalAccountService(
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/auth/register')) {
          registerBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'token': 'pptr_new',
              'account': {
                'email': 'new@example.com',
                'plan': 'free',
                'email_verified': false,
              },
              'usage': _usage,
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      }),
    );
    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('New to PlatePal? Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'new@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'password123');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(
      find.text('Please tick both boxes to create an account.'),
      findsOneWidget,
    );
    expect(registerBody, isNull);

    await tester.tap(find.text('I accept the terms of use'));
    await tester.tap(find.text('I am 16 or older, or my parents agreed.'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(registerBody!['accepted_terms_version'], '2026-12-22');
    expect(registerBody!['age_confirmed'], true);
    expect(find.text('Confirm your email'), findsOneWidget);
  });
}
