import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/modals/dish_log_modal.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/app_localizations_en.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/models/showcase_post.dart';
import 'package:platepal_tracker/screens/community/community_screen.dart';
import 'package:platepal_tracker/screens/community/post_detail_screen.dart';
import 'package:platepal_tracker/screens/dish_create_screen.dart';
import 'package:platepal_tracker/services/community/community_settings.dart';
import 'package:platepal_tracker/services/community/community_store.dart';
import 'package:platepal_tracker/services/community/showcase_api.dart';
import 'package:platepal_tracker/services/data/dish_import_draft.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:platepal_tracker/utils/legal_links.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/recording_http_client.dart';
import '../helpers/whole_app.dart';

final l10n = AppLocalizationsEn();

const postId = 'abcdefghijkl';
const postPath = '/v1/showcase/posts/$postId';
const importedPath = '$postPath/imported';

class FakeDishService extends DishService {
  final Map<String, Dish> dishes = {};

  @override
  Future<Dish> saveDish(Dish dish) async => dishes[dish.id] = dish;

  @override
  Future<Dish> updateDish(Dish dish) async => dishes[dish.id] = dish;

  @override
  Future<Dish?> getDishById(String id) async => dishes[id];
}

Map<String, dynamic> postJson({
  bool nutrition = true,
  bool image = false,
  String name = 'Linsen-Dal',
}) => {
  'id': postId,
  'origin': 'tracker',
  'lang': 'en',
  'title': name,
  'caption': 'Warm and cheap',
  'servings': 2,
  'ingredients': [
    for (final (n, a, kcal) in [
      ('Linsen', 200, 350),
      ('Reis', 150, 350),
      ('Kokosmilch', 100, 190),
    ])
      {
        'name': n,
        'amount': a,
        'unit': 'g',
        'nutrition': {'calories': kcal, 'protein': 10, 'carbs': 20, 'fat': 2},
      },
  ],
  if (nutrition)
    'nutrition': {'calories': 1130, 'protein': 52, 'carbs': 190, 'fat': 14},
  'author': {'public_id': 'mike', 'name': 'mike', 'avatar': null},
  'image':
      image
          ? {
            'card': 'https://tracker.plate-pal.de/v1/media/m1/card',
            'full': 'https://tracker.plate-pal.de/v1/media/m1/full',
            'og': 'https://tracker.plate-pal.de/v1/media/m1/og',
            'width': 800,
            'height': 600,
            'colour': '#aabbcc',
          }
          : null,
  'published_at': DateTime.now().toUtc().toIso8601String(),
  'stats': {'imports': 0},
};

late RecordingHttpClient client;
late FakeDishService dishes;
late List<Uri> launched;
late List<String> savedImages;
bool Function(Uri uri) opens = (_) => true;

Future<void> prepare({bool community = true}) async {
  sqfliteFfiInit();
  SharedPreferences.setMockInitialValues({
    CommunitySettings.enabledKey: community,
  });
  await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
  dishes = FakeDishService();
  launched = [];
  savedImages = [];
  opens = (_) => true;
}

Future<void> pumpDetail(
  WidgetTester tester, {
  Map<String, FakeAnswer>? answers,
  bool openedByLink = false,
  bool preload = true,
  bool community = true,
  Map<String, dynamic>? post,
  String? token,
  String id = postId,
}) async {
  await prepare(community: community);
  tester.view.physicalSize = const Size(900, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final json = post ?? postJson();
  client = RecordingHttpClient({
    postPath: FakeAnswer.json(json),
    importedPath: FakeAnswer.json({}),
    '/v1/reports': FakeAnswer.json({}),
    ...?answers,
  });
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PostDetailScreen(
        postId: id,
        preloaded: preload ? ShowcasePost.fromJson(json) : null,
        openedByLink: openedByLink,
        api: ShowcaseApi(httpClient: client),
        store: CommunityStore(),
        dishService: dishes,
        opener: (uri) async {
          launched.add(uri);
          return opens(uri);
        },
        imageSaver: (url) async {
          savedImages.add(url);
          return '/dish_images/photo.jpg';
        },
        sessionToken: () async => token,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> importAndSave(WidgetTester tester, {String? choose}) async {
  await tapText(tester, l10n.communityAddToDishes);
  if (choose != null) await tapText(tester, choose);
  await tester.tap(find.text(l10n.screensDishCreateCreateDish));
  await tester.pumpAndSettle();
}

Future<void> openMenu(WidgetTester tester, String entry) async {
  await tester.tap(find.byTooltip(l10n.communityPostMenuTooltip));
  await tester.pumpAndSettle();
  await tester.tap(find.text(entry));
  await tester.pumpAndSettle();
}

Map<String, dynamic> lastBody(String path) {
  final request = client.requestsTo(path).last as dynamic;
  return jsonDecode(request.body as String) as Map<String, dynamic>;
}

Map<String, dynamic> payloadOf(Uri uri) {
  final d = uri.queryParameters['d']!;
  return jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(d))))
      as Map<String, dynamic>;
}

void main() {
  feedTests();

  testWidgets(
    'shows ingredients with amounts, per-serving and whole-recipe values and the "not checked" line',
    (tester) async {
      await pumpDetail(tester);
      expect(find.text('Linsen'), findsOneWidget);
      expect(find.text('200 g'), findsOneWidget);
      expect(find.text('150 g'), findsOneWidget);
      expect(find.textContaining('565 kcal'), findsOneWidget);
      expect(find.textContaining('1130 kcal'), findsOneWidget);
      expect(find.text(l10n.communityValuesNotChecked), findsOneWidget);
      expect(find.text(l10n.communityTesterTestPlatePal), findsOneWidget);
    },
  );

  testWidgets(
    'a post without values shows "The author shared no nutrition values"',
    (tester) async {
      await pumpDetail(tester, post: postJson(nutrition: false));
      expect(find.text(l10n.communityNoNutritionShared), findsOneWidget);
      expect(find.textContaining('kcal'), findsNothing);
    },
  );

  testWidgets('the tester button opens the PlatePal steps page', (
    tester,
  ) async {
    await pumpDetail(tester);
    await tapText(tester, l10n.communityTesterTestPlatePal);
    expect(launched, [Uri.parse(LegalLinks.testPlatePalUrl)]);
  });

  testWidgets(
    '"Add to my dishes" opens the editor with every ingredient prefilled',
    (tester) async {
      await pumpDetail(tester);
      await tapText(tester, l10n.communityAddToDishes);
      final editor = tester.widget<DishCreateScreenAdvanced>(
        find.byType(DishCreateScreenAdvanced),
      );
      expect(editor.importedDraft!.source, 'post:$postId');
      expect(editor.importedDraft!.attribution, contains('@mike'));
      for (var i = 0; i < 3; i++) {
        expect(find.byKey(ValueKey('ingredient-amount-$i')), findsOneWidget);
      }
      expect(find.text('Linsen'), findsOneWidget);
      expect(find.text('Kokosmilch'), findsOneWidget);
      expect(dishes.dishes, isEmpty, reason: 'nothing is saved before Save');
    },
  );

  testWidgets(
    'after saving, the photo is stored locally, the import is recorded and counted once',
    (tester) async {
      await pumpDetail(tester, post: postJson(image: true));
      await importAndSave(tester);
      final store = CommunityStore();
      final first = await store.importedDishId(postId);
      expect(first, isNotNull);
      expect(client.requestsTo(importedPath), hasLength(1));
      expect(savedImages, ['https://tracker.plate-pal.de/v1/media/m1/full']);
      expect(dishes.dishes[first]!.imageUrl, '/dish_images/photo.jpg');

      await importAndSave(tester, choose: l10n.communityImportAddAsNew);
      expect(await store.importedDishId(postId), isNotNull);
      expect(client.requestsTo(importedPath), hasLength(1));
    },
  );

  testWidgets('a second import offers "Update my copy" or "Add as new"', (
    tester,
  ) async {
    await pumpDetail(tester);
    await importAndSave(tester);
    await tapText(tester, l10n.communityAddToDishes);
    expect(find.text(l10n.communityImportUpdateCopy), findsOneWidget);
    expect(find.text(l10n.communityImportAddAsNew), findsOneWidget);
    final firstId = dishes.dishes.keys.single;
    await tapText(tester, l10n.communityImportUpdateCopy);
    final editor = tester.widget<DishCreateScreenAdvanced>(
      find.byType(DishCreateScreenAdvanced),
    );
    expect(editor.replaceDish!.id, firstId);
    await tester.tap(find.text(l10n.screensDishCreateCreateDish));
    await tester.pumpAndSettle();
    expect(dishes.dishes.keys.single, firstId, reason: 'updated, not added');
    expect(client.requestsTo(importedPath), hasLength(1));
  });

  testWidgets('"Log now" saves and opens the log sheet', (tester) async {
    await pumpDetail(tester);
    await tapText(tester, l10n.communityLogNow);
    await tester.tap(find.text(l10n.screensDishCreateCreateDish));
    await tester.pumpAndSettle();
    expect(dishes.dishes, hasLength(1));
    expect(find.byType(DishLogModal), findsOneWidget);
  });

  testWidgets(
    '"Eat together" launches platepal://create-plate with name and ingredient names only',
    (tester) async {
      await pumpDetail(tester);
      await tapText(tester, l10n.communityMenuEatTogether);
      expect(launched, hasLength(1));
      expect(launched.single.scheme, 'platepal');
      expect(launched.single.host, 'create-plate');
      final payload = payloadOf(launched.single);
      expect(payload['v'], 1);
      expect(payload['source'], 'platepal-tracker');
      expect(payload['name'], 'Linsen-Dal');
      expect(payload['ingredients'], ['Linsen', 'Reis', 'Kokosmilch']);
      expect(payload.keys, isNot(contains('nutrition')));
      expect(payload.keys, isNot(contains('servings')));
      expect(jsonEncode(payload), isNot(contains('200')));
    },
  );

  testWidgets(
    '"Eat together" falls back to the web link when PlatePal is not installed',
    (tester) async {
      await pumpDetail(tester);
      opens = (uri) => uri.scheme == 'https';
      await tapText(tester, l10n.communityMenuEatTogether);
      expect(launched, hasLength(2));
      expect(launched.last.host, 'use.plate-pal.de');
      expect(launched.last.path, '/create-plate');
      expect(
        launched.last.queryParameters['d'],
        launched.first.queryParameters['d'],
      );
      expect(launched.last.queryParameters['d'], isNot(contains('=')));
    },
  );

  testWidgets(
    'the report sheet needs a category and the good-faith box, then posts once',
    (tester) async {
      await pumpDetail(tester, token: 'tok');
      await openMenu(tester, l10n.communityMenuReport);
      final send = find.widgetWithText(
        FilledButton,
        l10n.communityReportSubmit,
      );
      expect(tester.widget<FilledButton>(send).onPressed, isNull);

      await tapText(tester, l10n.communityReasonNotFood);
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
      await tester.ensureVisible(find.text(l10n.communityReportGoodFaith));
      await tester.tap(find.text(l10n.communityReportGoodFaith));
      await tester.pump();
      expect(tester.widget<FilledButton>(send).onPressed, isNotNull);
      expect(find.text(l10n.communityReportName), findsNothing);

      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(client.requestsTo('/v1/reports'), hasLength(1));
      final body = lastBody('/v1/reports');
      expect(body['target_type'], 'post');
      expect(body['target_id'], postId);
      expect(body['category'], 'not_food');
      expect(body['good_faith'], true);
      expect(body['lang'], 'en');
      expect(
        client.requestsTo('/v1/reports').single.headers['Authorization'],
        'Bearer tok',
      );
      expect(find.text(l10n.communityReportSent), findsOneWidget);
    },
  );

  testWidgets('a legal reason field appears for illegal content', (
    tester,
  ) async {
    await pumpDetail(tester, token: 'tok');
    await openMenu(tester, l10n.communityMenuReport);
    expect(find.text(l10n.communityReportLegalReason), findsNothing);
    await tapText(tester, l10n.communityReasonIllegalContent);
    expect(find.text(l10n.communityReportLegalReason), findsOneWidget);
  });

  testWidgets('signed out, the report sheet also asks for name and e-mail', (
    tester,
  ) async {
    await pumpDetail(tester);
    await openMenu(tester, l10n.communityMenuReport);
    final send = find.widgetWithText(FilledButton, l10n.communityReportSubmit);
    await tapText(tester, l10n.communityReasonSpamOrAds);
    await tester.ensureVisible(find.text(l10n.communityReportGoodFaith));
    await tester.tap(find.text(l10n.communityReportGoodFaith));
    await tester.pump();
    expect(find.text(l10n.communityReportName), findsOneWidget);
    expect(find.text(l10n.communityReportEmail), findsOneWidget);
    expect(tester.widget<FilledButton>(send).onPressed, isNull);

    await tester.enterText(
      find.widgetWithText(TextField, l10n.communityReportName),
      'Ada',
    );
    await tester.enterText(
      find.widgetWithText(TextField, l10n.communityReportEmail),
      'ada@example.org',
    );
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();
    final body = lastBody('/v1/reports');
    expect(body['name'], 'Ada');
    expect(body['email'], 'ada@example.org');
    expect(
      client
          .requestsTo('/v1/reports')
          .single
          .headers
          .containsKey('Authorization'),
      isFalse,
    );
  });

  testWidgets('a removed post shows the gone message instead of an error', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      preload: false,
      answers: {
        postPath: FakeAnswer.json({
          'error': {'code': 'platepal_post_gone', 'message': 'Gone.'},
        }, status: 410),
      },
    );
    expect(find.text(l10n.communityPostGone), findsOneWidget);
    expect(find.text(l10n.communityRetry), findsNothing);
  });

  testWidgets(
    'opened by link while the community is off: asks "Load it?" first, and Cancel sends nothing',
    (tester) async {
      await pumpDetail(
        tester,
        openedByLink: true,
        community: false,
        preload: false,
      );
      expect(client.requests, isEmpty);
      expect(find.text(l10n.communityLinkPromptTitle), findsOneWidget);
      await tester.tap(find.text(l10n.communityLinkCancel));
      await tester.pumpAndSettle();
      expect(client.requests, isEmpty);
    },
  );

  testWidgets('"Load" fetches that post and leaves the community off', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      openedByLink: true,
      community: false,
      preload: false,
    );
    await tester.tap(find.text(l10n.communityLinkLoad));
    await tester.pumpAndSettle();
    expect(client.requestsTo(postPath), hasLength(1));
    expect(find.text('Linsen-Dal'), findsWidgets);
    expect(await const CommunitySettings().enabled(), isFalse);
    expect(client.communityRequests.map((u) => u.path), [postPath]);
  });

  testWidgets(
    'a post opened by link can be reported while the community is off',
    (tester) async {
      await pumpDetail(
        tester,
        openedByLink: true,
        community: false,
        preload: false,
        token: 'tok',
      );
      await tester.tap(find.text(l10n.communityLinkLoad));
      await tester.pumpAndSettle();
      await openMenu(tester, l10n.communityMenuReport);
      await tapText(tester, l10n.communityReasonOther);
      await tester.ensureVisible(find.text(l10n.communityReportGoodFaith));
      await tester.tap(find.text(l10n.communityReportGoodFaith));
      await tester.pump();
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.communityReportSubmit),
      );
      await tester.pumpAndSettle();
      expect(client.requestsTo('/v1/reports'), hasLength(1));
    },
  );

  test('draftFromPost carries every ingredient, the yield and the source', () {
    final post = ShowcasePost.fromJson(postJson());
    final draft = draftFromPost(post, attribution: 'From @mike');
    expect(draft.source, 'post:$postId');
    expect(draft.ingredients.map((i) => i.name), [
      'Linsen',
      'Reis',
      'Kokosmilch',
    ]);
    expect(draft.ingredients.map((i) => i.amount), [200, 150, 100]);
    expect(draft.servings, 2);
    expect(draft.nutrition!.calories, 1130);
    expect(draft.description, 'Warm and cheap');
    expect(draft.attribution, 'From @mike');
  });
}

class _FeedHarness {
  static Future<void> pump(WidgetTester tester) async {
    await prepare();
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    client = RecordingHttpClient({
      '/v1/showcase/posts': FakeAnswer.json({
        'posts': [postJson()],
        'next_cursor': null,
      }),
      postPath: FakeAnswer.json(postJson()),
      importedPath: FakeAnswer.json({}),
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CommunityScreen(
          api: ShowcaseApi(httpClient: client),
          store: CommunityStore(),
          opener: (uri) async {
            launched.add(uri);
            return true;
          },
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }
}

void feedTests() {
  testWidgets('a stalled photo download does not hold up "Log now"', (
    tester,
  ) async {
    await pumpDetail(tester, post: postJson(image: true));
    final stalled = Completer<String?>();
    final screen = tester.widget<PostDetailScreen>(
      find.byType(PostDetailScreen),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PostDetailScreen(
          postId: postId,
          preloaded: screen.preloaded,
          api: screen.api,
          store: screen.store,
          dishService: dishes,
          imageSaver: (_) => stalled.future,
          sessionToken: () async => null,
        ),
      ),
    );
    await tapText(tester, l10n.communityLogNow);
    await tester.tap(find.text(l10n.screensDishCreateCreateDish));
    await tester.pumpAndSettle();
    expect(find.byType(DishLogModal), findsOneWidget);
    expect(dishes.dishes.values.single.imageUrl, isNull);
    // The photo gives up after 20 s and the dish stays without one.
    await tester.pump(const Duration(seconds: 21));
    expect(dishes.dishes.values.single.imageUrl, isNull);
  });

  testWidgets('a photo that arrives later is attached to the dish', (
    tester,
  ) async {
    await pumpDetail(tester, post: postJson(image: true));
    await importAndSave(tester);
    expect(dishes.dishes.values.single.imageUrl, '/dish_images/photo.jpg');
  });

  testWidgets(
    '"Update my copy" keeps favorite, createdAt, category and the own photo',
    (tester) async {
      await pumpDetail(tester, post: postJson(image: true));
      await importAndSave(tester);
      final id = dishes.dishes.keys.single;
      final created = DateTime(2020, 1, 2);
      dishes.dishes[id] = dishes.dishes[id]!.copyWith(
        isFavorite: true,
        createdAt: created,
        category: 'dinner',
        imageUrl: '/own/photo.jpg',
      );
      savedImages.clear();
      await tapText(tester, l10n.communityAddToDishes);
      await tapText(tester, l10n.communityImportUpdateCopy);
      await tester.tap(find.text(l10n.screensDishCreateCreateDish));
      await tester.pumpAndSettle();
      final updated = dishes.dishes[id]!;
      expect(dishes.dishes, hasLength(1));
      expect(updated.isFavorite, isTrue);
      expect(updated.createdAt, created);
      expect(updated.category, 'dinner');
      expect(updated.imageUrl, '/own/photo.jpg');
      expect(savedImages, isEmpty);
    },
  );

  testWidgets('an id that is not a post id shows not found and sends nothing', (
    tester,
  ) async {
    await pumpDetail(tester, id: '../../v1/me', preload: false);
    expect(find.text(l10n.communityPostNotFound), findsOneWidget);
    expect(client.requests, isEmpty);
  });

  testWidgets(
    'the route /community/post/:id?link=1 asks first while the community is off',
    (tester) async {
      final recorder = RecordingHttpClient();
      await withHttpClient(recorder, () async {
        await pumpWholeApp(tester, httpClient: recorder);
        await goTo(tester, '/community/post/$postId?link=1');
        expect(find.byType(PostDetailScreen), findsOneWidget);
        expect(find.text(l10n.communityLinkLoad), findsOneWidget);
      });
      expect(recorder.communityRequests, isEmpty);
    },
  );

  testWidgets(
    'a card opens the post page, its Add button the editor, its menu eat together and report',
    (tester) async {
      await _FeedHarness.pump(tester);
      await tester.tap(find.text('Linsen-Dal'));
      await tester.pumpAndSettle();
      expect(find.byType(PostDetailScreen), findsOneWidget);
      expect(find.text(l10n.communityValuesNotChecked), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await openMenu(tester, l10n.communityMenuEatTogether);
      expect(launched.single.scheme, 'platepal');

      await openMenu(tester, l10n.communityMenuReport);
      expect(find.text(l10n.communityReportGoodFaith), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.communityAddToDishes));
      await tester.pumpAndSettle();
      expect(find.byType(DishCreateScreenAdvanced), findsOneWidget);
    },
  );
}
