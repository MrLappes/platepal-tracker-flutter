import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/screens/dish_create_screen.dart';
import 'package:platepal_tracker/screens/settings/platepal_inbox_screen.dart';
import 'package:platepal_tracker/screens/settings/platepal_link_screen.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/data/platepal_dish_import.dart';

class _ThrowingService extends PlatePalAccountService {
  _ThrowingService(this.error);
  final Object error;

  @override
  Future<PlatePalLinkStatus> linkStatus() async => throw error;
}

class _FakeService extends PlatePalAccountService {
  _FakeService({
    this.linked = false,
    this.available = true,
    List<PlatePalInboxItem>? items,
  }) : items = items ?? [];

  bool linked;
  final bool available;
  List<PlatePalInboxItem> items;
  bool confirmPending = true;
  final List<String> calls = [];

  @override
  Future<PlatePalLinkStatus> linkStatus() async => PlatePalLinkStatus(
    available: available,
    linked: linked,
    since: linked ? DateTime(2026, 12, 20) : null,
  );

  @override
  Future<PlatePalLinkAttempt> linkStart() async {
    calls.add('start');
    return PlatePalLinkAttempt(
      linkId: 'LINKID_0123456789abcdef',
      verifier: 'V' * 43,
    );
  }

  @override
  Future<DateTime?> linkConfirm(PlatePalLinkAttempt attempt) async {
    calls.add('confirm');
    if (confirmPending) {
      throw const PlatePalAccountException(
        'pending',
        code: 'platepal_link_pending',
        statusCode: 409,
      );
    }
    linked = true;
    return DateTime(2026, 12, 20);
  }

  @override
  Future<void> linkDisconnect() async {
    calls.add('disconnect');
    linked = false;
  }

  @override
  Future<List<PlatePalInboxItem>> inboxList() async => items;

  @override
  Future<void> inboxDelete(String id) async {
    calls.add('delete:$id');
    items = items.where((i) => i.id != id).toList();
  }
}

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  test('PKCE challenge matches the backend vector', () {
    expect(
      pkceChallenge('A' * 43),
      'DwBzhbb51LfusnSGBa_hqYSgo7-j8BTQnip4TOnlzRo',
    );
    expect(newPkceVerifier().length, greaterThanOrEqualTo(43));
    final attempt = PlatePalLinkAttempt(linkId: 'abc', verifier: 'v' * 43);
    expect(attempt.platePalUri.scheme, 'platepal');
    expect(attempt.platePalUri.host, 'link');
    expect(attempt.platePalUri.queryParameters['c'], pkceChallenge('v' * 43));
    expect(attempt.platePalUri.toString(), isNot(contains('v' * 43)));
  });

  test('connect link redirects to the connection screen', () {
    expect(
      platePalConnectRedirect(Uri.parse('platepaltracker://connect-platepal')),
      '/settings/platepal',
    );
    expect(
      platePalConnectRedirect(Uri.parse('platepaltracker://import-dish?d=x')),
      isNull,
    );
    expect(
      platePalConnectRedirect(Uri.parse('https://connect-platepal')),
      isNull,
    );
  });

  testWidgets(
    'consent first, nothing is started before "Continue to PlatePal"',
    (tester) async {
      final service = _FakeService();
      final opened = <Uri>[];
      await tester.pumpWidget(
        _app(
          PlatePalLinkScreen(
            accountService: service,
            opener: (uri) async {
              opened.add(uri);
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('What is stored'), findsOneWidget);
      expect(find.text('What is not shared'), findsOneWidget);
      expect(service.calls, isEmpty);
      expect(opened, isEmpty);

      await tester.tap(find.text('Continue to PlatePal'));
      await tester.pumpAndSettle();
      expect(service.calls, ['start']);
      expect(opened.single.scheme, 'platepal');
      expect(opened.single.queryParameters['lid'], 'LINKID_0123456789abcdef');
      expect(
        find.text('Waiting for confirmation in PlatePal ...'),
        findsOneWidget,
      );

      // Still pending: stays waiting.
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();
      expect(
        find.text('Waiting for confirmation in PlatePal ...'),
        findsOneWidget,
      );

      service.confirmPending = false;
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();
      expect(find.text('Connected with PlatePal'), findsOneWidget);
      expect(find.textContaining('2026'), findsOneWidget);
    },
  );

  testWidgets(
    'PlatePal not installed keeps the consent screen and offers the store',
    (tester) async {
      await tester.pumpWidget(
        _app(
          PlatePalLinkScreen(
            accountService: _FakeService(),
            opener: (uri) async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue to PlatePal'));
      await tester.pumpAndSettle();
      expect(find.text('Get PlatePal', skipOffstage: false), findsOneWidget);
      expect(
        find.text('Waiting for confirmation in PlatePal ...'),
        findsNothing,
      );
    },
  );

  testWidgets('disconnect asks first, then deletes', (tester) async {
    final service = _FakeService(linked: true);
    await tester.pumpWidget(_app(PlatePalLinkScreen(accountService: service)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disconnect'));
    await tester.pumpAndSettle();
    expect(service.calls, isEmpty);
    await tester.tap(find.text('Disconnect').last);
    await tester.pumpAndSettle();
    expect(service.calls, ['disconnect']);
    expect(find.text('Continue to PlatePal'), findsOneWidget);
  });

  testWidgets('signed out asks to sign in instead of showing an error', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        PlatePalLinkScreen(
          accountService: _ThrowingService(
            const PlatePalAccountException(
              'Sign in first.',
              code: 'platepal_login_required',
              statusCode: 401,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Sign in to your account'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.textContaining("Couldn't check"), findsNothing);
  });

  testWidgets('unexpected error offers to check again', (tester) async {
    await tester.pumpWidget(
      _app(
        PlatePalLinkScreen(accountService: _ThrowingService(StateError('x'))),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining("Couldn't check"), findsOneWidget);
    expect(find.text('Check again'), findsOneWidget);
  });

  testWidgets('backend without linking says so', (tester) async {
    await tester.pumpWidget(
      _app(PlatePalLinkScreen(accountService: _FakeService(available: false))),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('not available right now'), findsOneWidget);
    expect(find.text('Continue to PlatePal'), findsNothing);
  });

  testWidgets(
    'inbox items open an unsaved dish form with the missing-nutrition mark',
    (tester) async {
      final service = _FakeService(
        linked: true,
        items: [
          const PlatePalInboxItem(
            id: 'i1',
            name: 'Veggie Curry',
            description: 'Mild',
            ingredients: ['Rice', 'Chickpeas'],
            role: 'joined',
            plateDate: '2026-12-24',
          ),
        ],
      );
      await tester.pumpWidget(
        _app(PlatePalInboxScreen(accountService: service)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nutrition missing'), findsOneWidget);
      expect(
        find.text('You joined this plate \u00b7 2026-12-24'),
        findsOneWidget,
      );
      await tester.tap(find.text('Add as dish'));
      await tester.pumpAndSettle();
      final form = tester.widget<DishCreateScreenAdvanced>(
        find.byType(DishCreateScreenAdvanced),
      );
      expect(form.dish, isNull);
      expect(form.importedDraft!.ingredients.map((i) => i.name), [
        'Rice',
        'Chickpeas',
      ]);
      expect(find.text('Fill in nutrition with AI'), findsOneWidget);
      expect(
        service.calls,
        isEmpty,
        reason: 'only removed once the dish is saved',
      );
    },
  );

  testWidgets('removing an item deletes it from the inbox', (tester) async {
    final service = _FakeService(
      linked: true,
      items: [
        const PlatePalInboxItem(
          id: 'i1',
          name: 'A',
          ingredients: [],
          role: 'hosted',
        ),
      ],
    );
    await tester.pumpWidget(_app(PlatePalInboxScreen(accountService: service)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(service.calls, ['delete:i1']);
    expect(find.textContaining('appear here for 30 days'), findsOneWidget);
  });
}
