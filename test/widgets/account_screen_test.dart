import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/screens/settings/account_screen.dart';
import 'package:platepal_tracker/screens/settings/cloud_dishes_screen.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:platepal_tracker/l10n/localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('account screen validates fields and signs in', (tester) async {
    final service = PlatePalAccountService(
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/auth/login')) {
          return http.Response(
            jsonEncode({
              'token': 'pptr_aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
              'account': {'email': 'alice@example.com', 'plan': 'free'},
              'usage': {
                'month': '2026-12',
                'limit_usd': 2.0,
                'used_usd': 0.2,
                'remaining_usd': 1.8,
                'request_count': 2,
                'resets_at': '2027-01-01T00:00:00Z',
                'default_model': 'google/gemini-3.5-flash-lite',
                'service_available': true,
              },
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AccountScreen(accountService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PLATEPAL ACCOUNT'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );

    await tester.tap(find.text('New to PlatePal? Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Already have an account? Sign in'), findsOneWidget);

    await tester.tap(find.text('Already have an account? Sign in'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'alice@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'password123');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Signed in as alice@example.com'), findsOneWidget);
    expect(find.text(r'$1.80 of $2.00 left this month'), findsOneWidget);
    expect(await SecureKeyStore.readAccountToken(), isNotNull);
  });

  testWidgets('online dishes asks for sign-in when logged out', (
    tester,
  ) async {
    final service = PlatePalAccountService(
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CloudDishesScreen(accountService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Sign in to save or share dishes online.'),
      findsOneWidget,
    );
    expect(find.text('Open account'), findsOneWidget);
  });
}
