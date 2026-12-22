import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/providers/locale_provider.dart';
import 'package:platepal_tracker/providers/theme_provider.dart';
import 'package:platepal_tracker/screens/menu_screen.dart';
import 'package:provider/provider.dart';
import 'package:platepal_tracker/screens/settings/legal_screen.dart';
import 'package:platepal_tracker/services/ai/ai_consent_service.dart';
import 'package:platepal_tracker/services/health_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../helpers/ai_consent_prefs.dart';

class _RecordingLauncher extends UrlLauncherPlatform {
  final launched = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: home,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingLauncher launcher;
  late UrlLauncherPlatform previous;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues(aiConsentPrefs());
    launcher = _RecordingLauncher();
    previous = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
  });
  tearDown(() => UrlLauncherPlatform.instance = previous);

  Future<void> bigScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows the impressum and opens the policy and terms', (
    tester,
  ) async {
    await bigScreen(tester);
    await tester.pumpWidget(_app(const LegalScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Pater-Frey-Ring 75'), findsOneWidget);
    expect(find.textContaining('86698 Oberndorf am Lech'), findsOneWidget);
    expect(find.text('Estimates, not medical advice'), findsOneWidget);

    await tester.tap(find.text('Privacy policy'));
    await tester.pump();
    await tester.tap(find.text('Terms of use'));
    await tester.pump();
    expect(
      launcher.launched,
      containsAll([
        'https://plate-pal.de/tracker/privacy',
        'https://plate-pal.de/tracker/terms',
      ]),
    );
  });

  testWidgets('opens the community rules', (tester) async {
    await bigScreen(tester);
    await tester.pumpWidget(_app(const LegalScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Community rules'));
    await tester.pump();
    expect(launcher.launched, contains('https://plate-pal.de/recipes/rules'));
  });

  testWidgets('links to the web impressum and the web AI notice', (
    tester,
  ) async {
    await bigScreen(tester);
    await tester.pumpWidget(_app(const LegalScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Impressum on the web'));
    await tester.pump();
    await tester.tap(find.text('AI notice on the web'));
    await tester.pump();
    expect(
      launcher.launched,
      containsAll([
        'https://plate-pal.de/impressum',
        'https://plate-pal.de/tracker/ai',
      ]),
    );
  });

  testWidgets('impressum e-mail opens a mailto link', (tester) async {
    await bigScreen(tester);
    await tester.pumpWidget(_app(const LegalScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('info@plate-pal.de'));
    await tester.pump();
    expect(launcher.launched.single, 'mailto:info@plate-pal.de');
  });

  testWidgets('withdrawing consent switches AI off', (tester) async {
    await bigScreen(tester);
    await tester.pumpWidget(_app(const LegalScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('PlatePal AI: agreed on'), findsOneWidget);

    await tester.tap(find.text('Withdraw consent'));
    await tester.pumpAndSettle();
    expect(await AiConsentService.hasConsent(AiMode.managed), isFalse);
    expect(await AiConsentService.hasConsent(AiMode.byok), isFalse);
    expect(find.textContaining("haven't agreed"), findsOneWidget);
  });

  testWidgets('health access can be withdrawn from the consent area', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(
      aiConsentPrefs({'health_connected': true}),
    );
    await bigScreen(tester);
    await tester.pumpWidget(_app(const LegalScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Health access'), findsOneWidget);
    await tester.tap(find.text('Disconnect health data'));
    // the platform channel call to revoke access completes in real time
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(HealthService().isConnected, isFalse);
    expect(
      (await SharedPreferences.getInstance()).getBool('health_connected'),
      isFalse,
    );
    expect(find.text('Disconnect health data'), findsNothing);
    expect(find.textContaining('Nothing is read or written'), findsOneWidget);
  });

  testWidgets('no health withdrawal is offered while Health is off', (
    tester,
  ) async {
    await bigScreen(tester);
    await tester.pumpWidget(_app(const LegalScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Disconnect health data'), findsNothing);
  });

  testWidgets('the menu reaches the legal screen in one tap', (tester) async {
    await bigScreen(tester);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const MenuScreen()),
        GoRoute(
          path: '/settings/legal',
          builder: (_, _) => const LegalScreen(),
        ),
      ],
    );
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: ThemeProvider(prefs: prefs)),
          ChangeNotifierProvider.value(value: LocaleProvider(prefs: prefs)),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('LEGAL & PRIVACY'));
    await tester.pumpAndSettle();
    expect(find.byType(LegalScreen), findsOneWidget);
  });
}
