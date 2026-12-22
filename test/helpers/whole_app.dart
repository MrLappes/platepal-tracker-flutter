import 'package:material_ui/material_ui.dart' show Navigator;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:platepal_tracker/main.dart';
import 'package:platepal_tracker/providers/locale_provider.dart';
import 'package:platepal_tracker/providers/theme_provider.dart';
import 'package:platepal_tracker/services/community/community_settings.dart';
import 'package:platepal_tracker/services/onboarding_service.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/services/storage/storage_service_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Runs [body] with [client] as the `http` package's default client, so every
/// `http.get` and `http.Client()` in the app goes through it. Wrap the whole
/// test body: callbacks that run later (widget builds, timers) only see the
/// client when they were started inside this zone.
Future<T> withHttpClient<T>(http.Client client, Future<T> Function() body) =>
    http.runWithClient(body, () => client);

/// Pumps the whole app (router, providers, onboarding already done) with the
/// community switch set to [community]. Call it inside [withHttpClient] using
/// the same [httpClient]; it fails when that is not the case, so a test cannot
/// pass because the recorder never saw the app.
Future<void> pumpWholeApp(
  WidgetTester tester, {
  required http.Client httpClient,
  bool community = false,
}) async {
  sqfliteFfiInit();
  SharedPreferences.setMockInitialValues({
    OnboardingService.completedKey: true,
    CommunitySettings.enabledKey: community,
  });
  await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: ThemeProvider(prefs: prefs)),
        ChangeNotifierProvider.value(value: LocaleProvider(prefs: prefs)),
        ChangeNotifierProvider.value(value: StorageServiceProvider()),
      ],
      child: const PlatePalApp(),
    ),
  );
  await tester.pumpAndSettle();
  // The recorder must be the default client of this zone.
  final probe = http.Client();
  expect(
    identical(probe, httpClient),
    isTrue,
    reason: 'wrap the test body in withHttpClient(client, ...)',
  );
  probe.close();
}

/// Navigates to [location] through the app router.
Future<void> goTo(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(Navigator).first)).go(location);
  await settleBriefly(tester);
}

/// Lets a screen load without waiting for endless animations (spinners).
Future<void> settleBriefly(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}
