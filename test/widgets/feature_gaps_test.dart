import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:platepal_tracker/components/ui/offline_banner.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/components/modals/log_food_sheet.dart';
import 'package:platepal_tracker/screens/meals_screen.dart';
import 'package:platepal_tracker/screens/settings/about_screen.dart';
import 'package:platepal_tracker/screens/settings/contributors_screen.dart';
import 'package:platepal_tracker/services/account/cloud_sync_policy.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';

Widget _app(Widget home, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

class _NoDishes extends DishService {
  @override
  Future<List<Dish>> getAllDishes() async => [];
}

class _Account extends PlatePalAccountService {
  _Account({this.email, this.linked = false, this.count = 0});

  final String? email;
  final bool linked;
  final int count;

  @override
  Future<String?> storedEmail() async => email;

  @override
  Future<PlatePalLinkStatus> linkStatus() async =>
      PlatePalLinkStatus(available: true, linked: linked);

  @override
  Future<List<PlatePalInboxItem>> inboxList() async => [
    for (var i = 0; i < count; i++)
      PlatePalInboxItem(
        id: '$i',
        name: 'Plate $i',
        ingredients: const [],
        role: 'joined',
      ),
  ];
}

class _Source implements ConnectivitySource {
  _Source(this.initial);

  final List<ConnectivityResult> initial;
  final controller = StreamController<List<ConnectivityResult>>.broadcast();

  @override
  Future<List<ConnectivityResult>> check() async => initial;

  @override
  Stream<List<ConnectivityResult>> get changes => controller.stream;
}

void main() {
  group('Meals "From PlatePal" chip', () {
    testWidgets('shows the count when linked and the inbox has plates', (
      tester,
    ) async {
      var opened = 0;
      await tester.pumpWidget(
        _app(
          MealsScreen(
            dishService: _NoDishes(),
            accountService: _Account(email: 'a@b.c', linked: true, count: 3),
            onOpenInbox: (_) async => opened++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('From PlatePal \u00b7 3'), findsOneWidget);
      await tester.tap(find.text('From PlatePal \u00b7 3'));
      await tester.pumpAndSettle();
      expect(opened, 1);
    });

    for (final (name, account) in [
      ('signed out', _Account()),
      ('not linked', _Account(email: 'a@b.c', count: 2)),
      ('empty inbox', _Account(email: 'a@b.c', linked: true)),
    ]) {
      testWidgets('is hidden when $name', (tester) async {
        await tester.pumpWidget(
          _app(MealsScreen(dishService: _NoDishes(), accountService: account)),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('From PlatePal'), findsNothing);
      });
    }
  });

  group('log meal sheet PlatePal source', () {
    for (final (linked, expected) in [
      (true, findsOneWidget),
      (false, findsNothing),
    ]) {
      testWidgets('linked=$linked', (tester) async {
        await tester.pumpWidget(
          _app(
            Scaffold(
              body: LogFoodSheet(
                dishService: _NoDishes(),
                accountService: _Account(email: 'a@b.c', linked: linked),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.widgetWithText(ActionChip, 'From PlatePal'), expected);
      });
    }
  });

  group('OfflineBanner', () {
    testWidgets('shows the offline line without a connection', (tester) async {
      final source = _Source([ConnectivityResult.none]);
      await tester.pumpWidget(
        _app(Scaffold(body: OfflineBanner(source: source))),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('No connection. Your entries are safe on this device.'),
        findsOneWidget,
      );

      source.controller.add([ConnectivityResult.wifi]);
      await tester.pumpAndSettle();
      expect(find.textContaining('No connection'), findsNothing);
    });

    testWidgets('stays hidden while online', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: OfflineBanner(source: _Source([ConnectivityResult.wifi])),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('No connection'), findsNothing);
    });
  });

  testWidgets('contributors screen has a thank-you and no donation link', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const ContributorsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Buy Me Creatine'), findsNothing);
    expect(find.textContaining('Thanks to everyone'), findsOneWidget);
  });

  testWidgets('about screen describes the app and shows the right links', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'PlatePal Tracker',
      packageName: 'com.platepal.platepaltracker',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    await tester.pumpWidget(_app(const AboutScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Why PlatePal?'), findsOneWidget);
    expect(find.textContaining('privacy-focused'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('plate-pal.de'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('github.com/MrLappes/platepal-tracker-flutter'),
      findsOneWidget,
    );
    expect(find.text('plate-pal.de'), findsOneWidget);
  });
}
