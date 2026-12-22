import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/community/post_card.dart';
import 'package:platepal_tracker/components/community/tester_card.dart';
import 'package:platepal_tracker/components/ui/custom_tab_bar.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/app_localizations_en.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/showcase_post.dart';
import 'package:platepal_tracker/screens/community/community_screen.dart';
import 'package:platepal_tracker/screens/main_navigation_screen.dart';
import 'package:platepal_tracker/services/community/community_settings.dart';
import 'package:platepal_tracker/services/community/community_store.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/community/showcase_api.dart';
import 'package:platepal_tracker/services/community/social_api.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/providers/locale_provider.dart';
import 'package:platepal_tracker/providers/theme_provider.dart';
import 'package:platepal_tracker/services/storage/storage_service_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/recording_http_client.dart';
import '../helpers/whole_app.dart';

final l10n = AppLocalizationsEn();

Map<String, dynamic> postJson(
  String id, {
  String title = 'Linsen-Dal',
  String author = 'mike',
  bool nutrition = true,
  String origin = 'tracker',
}) => {
  'id': id,
  'origin': origin,
  'lang': 'en',
  'title': title,
  'servings': 2,
  'ingredients': [
    {'name': 'Linsen', 'amount': 200, 'unit': 'g'},
  ],
  if (nutrition)
    'nutrition': {'calories': 1130, 'protein': 52, 'carbs': 190, 'fat': 14},
  'author': {'public_id': author, 'name': author, 'avatar': null},
  'image': null,
  'published_at':
      DateTime.now()
          .toUtc()
          .subtract(const Duration(hours: 2))
          .toIso8601String(),
  'stats': {'imports': 0},
};

FakeAnswer page(List<Map<String, dynamic>> posts, {String? next}) =>
    FakeAnswer.json({'posts': posts, 'next_cursor': next});

const feedPath = '/v1/showcase/posts';

Widget app(Widget home) => MaterialApp(
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Future<void> prepare({bool enabled = true, bool dismissed = false}) async {
  sqfliteFfiInit();
  SharedPreferences.setMockInitialValues({
    CommunitySettings.enabledKey: enabled,
    CommunitySettings.testerCardDismissedKey: dismissed,
  });
  await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
}

Future<void> pumpScreen(
  WidgetTester tester,
  RecordingHttpClient client, {
  List<Uri>? launched,
  List<String>? shared,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 3000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    app(
      CommunityScreen(
        api: ShowcaseApi(httpClient: client),
        store: CommunityStore(),
        opener: (uri) async {
          launched?.add(uri);
          return true;
        },
        sharer: (text) async => shared?.add(text),
      ),
    ),
  );
  await settleBriefly(tester);
}

Future<void> openCardMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip(l10n.communityPostMenuTooltip).first);
  await tester.pumpAndSettle();
}

/// Opens the Menu tab and scrolls the Community row (last in the list) into
/// view.
Future<void> openMenuTab(WidgetTester tester) async {
  await tester.tap(find.text(l10n.componentsUiCustomTabBarMenu));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.text(l10n.communityMenuSubtitle),
    300,
    scrollable: find.byType(Scrollable).last,
  );
}

class _Offline extends RecordingHttpClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    sent.add(request);
    throw const SocketException('no network');
  }
}

void main() {
  testWidgets('the feature-off answer shows "opens soon", not an error', (
    tester,
  ) async {
    await prepare();
    final client = RecordingHttpClient({
      feedPath: FakeAnswer.json({
        'error': {
          'code': 'platepal_showcase_off',
          'message': 'The showcase is switched off.',
        },
      }, status: 503),
    });
    await pumpScreen(tester, client);
    expect(find.text(l10n.communitySoonTitle), findsOneWidget);
    expect(find.text(l10n.communitySoonText), findsOneWidget);
    expect(find.text(l10n.communityLoadFailed), findsNothing);
    expect(find.text(l10n.communityRetry), findsNothing);
  });

  testWidgets('a signed-in admin in preview reads the feed with the bearer', (
    tester,
  ) async {
    await prepare();
    SharedPreferences.setMockInitialValues({
      CommunitySettings.enabledKey: true,
      CommunitySettings.testerCardDismissedKey: true,
      'platepal_account_email': 'a@example.com',
    });
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({
      'platepal_account_token': 'session-1',
    });
    final client = RecordingHttpClient({
      '/v1/social/me': FakeAnswer.json({
        'joined': false,
        'can_submit': false,
        'submissions': 'admin',
        'rules_version': 'v',
        'showcase_preview': true,
        'can_view_showcase': true,
      }),
      feedPath: page([postJson('a')]),
    });
    final account = PlatePalAccountService(httpClient: client);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        CommunityScreen(
          api: ShowcaseApi(httpClient: client, account: account),
          social: SocialApi(httpClient: client, account: account),
          store: CommunityStore(),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await settleBriefly(tester);
    final feed = client.requestsTo(feedPath).single;
    expect(feed.headers['Authorization'], 'Bearer session-1');
    expect(find.byType(PostCard), findsOneWidget);
  });

  testWidgets('a stale "may not view" flag never hides a public feed', (
    tester,
  ) async {
    await prepare();
    SharedPreferences.setMockInitialValues({
      CommunitySettings.enabledKey: true,
      CommunitySettings.testerCardDismissedKey: true,
      CommunitySettings.showcasePreviewKey: false,
      CommunitySettings.canViewShowcaseKey: false,
    });
    final client = RecordingHttpClient({
      feedPath: page([postJson('a')]),
    });
    await pumpScreen(tester, client);
    expect(find.byType(PostCard), findsOneWidget);
    expect(find.text(l10n.communitySoonTitle), findsNothing);
  });

  testWidgets(
    'the menu shows a Community row and no fifth tab while the community is off',
    (tester) async {
      final client = RecordingHttpClient();
      await withHttpClient(client, () async {
        await pumpWholeApp(tester, httpClient: client);
        expect(
          tester.widget<CustomTabBar>(find.byType(CustomTabBar)).showCommunity,
          isFalse,
        );
        expect(find.byType(BottomNavigationBar), findsOneWidget);
        expect(
          tester
              .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
              .items,
          hasLength(4),
        );
        await openMenuTab(tester);
        expect(find.text(l10n.communityMenuSubtitle), findsOneWidget);
        expect(client.communityRequests, isEmpty);
      });
    },
  );

  testWidgets(
    '"Not now" leaves the community off and sends nothing; "Browse" turns it on and loads the feed',
    (tester) async {
      final client = RecordingHttpClient({
        feedPath: page([postJson('aaaaaaaaaaaa')]),
      });
      await withHttpClient(client, () async {
        await pumpWholeApp(tester, httpClient: client);
        await openMenuTab(tester);

        await tester.tap(find.text(l10n.communityMenuSubtitle));
        await tester.pumpAndSettle();
        expect(find.text(l10n.communityIntroBrowse), findsOneWidget);
        await tester.tap(find.text(l10n.communityIntroNotNow));
        await tester.pumpAndSettle();
        expect(await const CommunitySettings().enabled(), isFalse);
        expect(client.communityRequests, isEmpty);
        expect(find.text(l10n.communityIntroNotNow), findsNothing);

        await openMenuTab(tester);
        await tester.tap(find.text(l10n.communityMenuSubtitle));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.communityIntroBrowse));
        await settleBriefly(tester);
        expect(await const CommunitySettings().enabled(), isTrue);
        expect(client.requestsTo(feedPath), hasLength(1));
        expect(find.text('Linsen-Dal'), findsOneWidget);
      });
    },
  );

  testWidgets('the fifth tab appears after turning the community on', (
    tester,
  ) async {
    final client = RecordingHttpClient({feedPath: page([])});
    await withHttpClient(client, () async {
      await pumpWholeApp(tester, httpClient: client, community: true);
      final labels = tester
          .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
          .items
          .map((item) => item.label);
      expect(labels, [
        l10n.componentsUiCustomTabBarMeals,
        l10n.componentsUiCustomTabBarCalendar,
        l10n.componentsUiCustomTabBarChat,
        l10n.communityTabLabel,
        l10n.componentsUiCustomTabBarMenu,
      ]);
    });
  });

  testWidgets(
    'a start with the community on has five tabs at once, keeps the first tab and makes no request until the tab opens',
    (tester) async {
      final client = RecordingHttpClient({feedPath: page([])});
      await withHttpClient(client, () async {
        await pumpWholeApp(tester, httpClient: client, community: true);
        final bar = find.byType(BottomNavigationBar);
        expect(tester.widget<BottomNavigationBar>(bar).items, hasLength(5));
        expect(tester.widget<BottomNavigationBar>(bar).currentIndex, 0);
        expect(client.requestsTo(feedPath), isEmpty);
        await tester.tap(find.text(l10n.communityTabLabel));
        await settleBriefly(tester);
        expect(client.requestsTo(feedPath), hasLength(1));
        await tester.tap(find.text(l10n.componentsUiCustomTabBarMeals));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.communityTabLabel));
        await settleBriefly(tester);
        expect(client.requestsTo(feedPath), hasLength(1));
      });
    },
  );

  testWidgets(
    'the first frame of a start with the community on already has five tabs and keeps initialIndex',
    (tester) async {
      await prepare();
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: ThemeProvider(prefs: prefs)),
            ChangeNotifierProvider.value(value: LocaleProvider(prefs: prefs)),
            ChangeNotifierProvider.value(value: StorageServiceProvider()),
          ],
          child: app(
            const MainNavigationScreen(
              initialIndex: 1,
              openLogFoodOnStart: true,
            ),
          ),
        ),
      );
      await tester.pump();
      final bar = tester.widget<BottomNavigationBar>(
        find.byType(BottomNavigationBar),
      );
      expect(bar.items, hasLength(5));
      expect(bar.currentIndex, 1);
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester
            .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
            .currentIndex,
        1,
      );
    },
  );

  testWidgets(
    'a card shows title, author, origin and per-serving values, or "No amounts yet"',
    (tester) async {
      await prepare();
      final client = RecordingHttpClient({
        feedPath: page([
          postJson('aaaaaaaaaaaa'),
          postJson(
            'bbbbbbbbbbbb',
            title: 'Sonntagsbraten',
            author: 'jo',
            nutrition: false,
            origin: 'platepal',
          ),
        ]),
      });
      await pumpScreen(tester, client);
      expect(find.text('Linsen-Dal'), findsOneWidget);
      expect(find.textContaining('@mike'), findsOneWidget);
      expect(find.textContaining(l10n.communityFromTracker), findsOneWidget);
      // 1130 kcal for 2 servings: 565 per serving.
      expect(find.textContaining('565 kcal'), findsOneWidget);
      expect(find.textContaining('P 26'), findsOneWidget);
      expect(find.textContaining(l10n.communityFromPlatePal), findsOneWidget);
      expect(find.text(l10n.communityNoAmounts), findsOneWidget);
    },
  );

  testWidgets('report and block are two separate menu entries', (tester) async {
    await prepare();
    final client = RecordingHttpClient({
      feedPath: page([postJson('aaaaaaaaaaaa')]),
    });
    await pumpScreen(tester, client);
    await openCardMenu(tester);
    expect(find.text(l10n.communityMenuReport), findsOneWidget);
    expect(find.text(l10n.communityMenuBlock('mike')), findsOneWidget);
  });

  testWidgets(
    'blocking hides the author\'s posts at once and after a restart',
    (tester) async {
      await prepare();
      final client = RecordingHttpClient({
        feedPath: page([
          postJson('aaaaaaaaaaaa'),
          postJson('bbbbbbbbbbbb', title: 'Pasta', author: 'jo'),
          postJson('cccccccccccc', title: 'Reis', author: 'mike'),
        ]),
      });
      await pumpScreen(tester, client);
      await openCardMenu(tester);
      await tester.tap(find.text(l10n.communityMenuBlock('mike')));
      await tester.pumpAndSettle();
      expect(find.text('Linsen-Dal'), findsNothing);
      expect(find.text('Reis'), findsNothing);
      expect(find.text('Pasta'), findsOneWidget);
      expect(await CommunityStore().blockedAuthors(), {'mike'});

      // A restart: a fresh screen over the same database.
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, client);
      expect(find.text('Linsen-Dal'), findsNothing);
      expect(find.text('Pasta'), findsOneWidget);
    },
  );

  testWidgets('offline shows the cached page under the offline banner', (
    tester,
  ) async {
    await prepare();
    await CommunityStore().cacheFeed([
      ShowcasePost.fromJson(postJson('aaaaaaaaaaaa')),
      ShowcasePost.fromJson(postJson('bbbbbbbbbbbb', title: 'Pasta')),
    ]);
    await pumpScreen(tester, _Offline());
    expect(find.text(l10n.communityOfflineBanner), findsOneWidget);
    expect(find.text('Linsen-Dal'), findsOneWidget);
    expect(find.text('Pasta'), findsOneWidget);
  });

  testWidgets(
    'the tester card opens the PlatePal steps page, shares the Tracker steps page and stays closed once dismissed',
    (tester) async {
      await prepare();
      final client = RecordingHttpClient({
        feedPath: page([postJson('aaaaaaaaaaaa')]),
      });
      final launchedUrls = <Uri>[];
      final sharedTexts = <String>[];
      await pumpScreen(
        tester,
        client,
        launched: launchedUrls,
        shared: sharedTexts,
      );
      await tester.tap(find.text(l10n.communityTesterTestPlatePal));
      expect(
        launchedUrls.single.toString(),
        'https://plate-pal.de/go/test/platepal',
      );
      await tester.tap(find.text(l10n.communityTesterInvite));
      expect(
        sharedTexts.single,
        contains('https://plate-pal.de/go/test/tracker'),
      );
      await tester.tap(find.byTooltip(l10n.communityTesterDismiss));
      await settleBriefly(tester);
      expect(find.byType(TesterCard), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, client);
      expect(find.byType(TesterCard), findsNothing);
    },
  );

  test('no Play link is written anywhere in lib/', () {
    final play = RegExp(r'play\.google\.com/apps/(testing|internaltest)');
    final hits = [
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            play.hasMatch(entity.readAsStringSync()))
          entity.path,
    ];
    expect(hits, isEmpty);
  });

  testWidgets('load more fetches the next cursor and stops at null', (
    tester,
  ) async {
    await prepare();
    final client = _Paged();
    await pumpScreen(tester, client);
    expect(find.text('Linsen-Dal'), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.communityLoadMore));
    await tester.tap(find.text(l10n.communityLoadMore));
    await settleBriefly(tester);
    expect(client.sent.last.url.queryParameters['cursor'], 'c1');
    expect(find.text('Pasta'), findsOneWidget);
    expect(find.text(l10n.communityLoadMore), findsNothing);
  });

  test('a post survives the local cache with its image and ingredients', () {
    final json = postJson('aaaaaaaaaaaa')
      ..['image'] = {
        'card': 'https://tracker.plate-pal.de/v1/media/m/card',
        'full': 'https://tracker.plate-pal.de/v1/media/m/full',
        'width': 800,
        'height': 600,
        'colour': '#a1b2c3',
      };
    final post = ShowcasePost.fromJson(json);
    final again = ShowcasePost.fromJson(post.toJson());
    expect(again.image?.card, post.image?.card);
    expect(again.image?.colour, '#a1b2c3');
    expect(again.ingredients.single.name, 'Linsen');
    expect(again.nutrition?.calories, 1130);
    expect(again.author.publicId, 'mike');
    expect(again.publishedAt.isAtSameMomentAs(post.publishedAt), isTrue);
  });

  test('PostMenuAction lists the four entries', () {
    expect(PostMenuAction.values, hasLength(4));
  });
}

class _Paged extends RecordingHttpClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final cursor = request.url.queryParameters['cursor'];
    final answer =
        cursor == null
            ? page([postJson('aaaaaaaaaaaa')], next: 'c1')
            : page([postJson('bbbbbbbbbbbb', title: 'Pasta')]);
    sent.add(request);
    return Future.value(
      http.StreamedResponse(
        Stream.value(utf8.encode(answer.body)),
        answer.status,
        request: request,
      ),
    );
  }
}
