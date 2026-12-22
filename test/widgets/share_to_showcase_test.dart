import 'dart:convert';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/community/share_to_showcase_sheet.dart';
import 'package:platepal_tracker/components/community/showcase_messages.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/app_localizations_en.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/screens/community/my_posts_screen.dart';
import 'package:platepal_tracker/screens/dish_create_screen.dart';
import 'package:platepal_tracker/screens/meals_screen.dart';
import 'package:platepal_tracker/services/community/community_store.dart';
import 'package:platepal_tracker/services/account/cloud_sync_policy.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/community/community_settings.dart';
import 'package:platepal_tracker/services/community/dish_ref.dart';
import 'package:platepal_tracker/services/community/post_payload.dart';
import 'package:platepal_tracker/services/community/showcase_api.dart';
import 'package:platepal_tracker/services/community/social_api.dart';
import 'package:platepal_tracker/services/integrity/play_integrity_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:platepal_tracker/utils/image_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/recording_http_client.dart';

final l10n = AppLocalizationsEn();

class _NoIntegrity implements IntegrityTokenSource {
  @override
  Future<String?> tokenFor(String requestBody) async => null;

  @override
  Future<String?> tokenForBytes(List<int> requestBody) async => null;
}

class _Connectivity implements ConnectivitySource {
  _Connectivity(this.results);
  final List<ConnectivityResult> results;

  @override
  Future<List<ConnectivityResult>> check() async => results;

  @override
  Stream<List<ConnectivityResult>> get changes => const Stream.empty();
}

class _SpyStore extends CommunityStore {
  _SpyStore(this.onClear);
  final void Function() onClear;

  @override
  Future<void> clearFeed() async => onClear();
}

class _StubDishService extends DishService {
  _StubDishService(this.dishes);
  final List<Dish> dishes;

  @override
  Future<List<Dish>> getAllDishes() async => dishes;
}

const _meJoined = {
  'joined': true,
  'can_submit': true,
  'submissions': 'admin',
  'rules_version': '2026-12-22',
  'profile': {
    'handle': 'mike',
    'display_name': 'Mike',
    'avatar': 'tilli-1',
    'public_id': 'mike',
  },
};
const _mePaused = {
  'joined': true,
  'can_submit': false,
  'submissions': 'admin',
  'rules_version': '2026-12-22',
  'profile': {
    'handle': 'mike',
    'display_name': 'Mike',
    'avatar': 'tilli-1',
    'public_id': 'mike',
  },
};
const _meCannotJoin = {
  'joined': false,
  'can_join': false,
  'can_submit': false,
  'submissions': 'admin',
  'rules_version': '2026-12-22',
};
const _meNew = {
  'joined': false,
  'can_join': true,
  'can_submit': false,
  'submissions': 'admin',
  'rules_version': '2026-12-22',
};

final dish = Dish(
  id: '1700000000000',
  name: 'Linsen-Dal',
  servings: 2,
  category: 'dinner',
  ingredients: const [
    Ingredient(
      id: 'i1',
      name: 'Linsen',
      amount: 200,
      unit: 'g',
      nutrition: NutritionInfo(calories: 350, protein: 25, carbs: 60, fat: 2),
    ),
  ],
  nutrition: const NutritionInfo(
    calories: 700,
    protein: 50,
    carbs: 120,
    fat: 4,
  ),
  createdAt: DateTime(2026, 12, 1),
  updatedAt: DateTime(2026, 12, 1),
);

Uint8List jpeg({int width = 800, int height = 600}) =>
    Uint8List.fromList(img.encodeJpg(img.Image(width: width, height: height)));

Map<String, dynamic> _json(http.BaseRequest request) =>
    jsonDecode((request as http.Request).body) as Map<String, dynamic>;

late RecordingHttpClient client;
late SocialApi api;

Future<void> setUpApi(
  Map<String, FakeAnswer> answers, {
  bool communityOn = true,
}) async {
  SharedPreferences.setMockInitialValues({
    CommunitySettings.enabledKey: communityOn,
  });
  SecureKeyStore.resetForTesting();
  FlutterSecureStorage.setMockInitialValues({
    'platepal_account_token': 'session-1',
  });
  client = RecordingHttpClient(answers);
  api = SocialApi(
    httpClient: client,
    account: PlatePalAccountService(httpClient: client),
  );
}

Map<String, FakeAnswer> answersFor(
  Object me, {
  List<Map<String, dynamic>> mine = const [],
}) => {
  'GET /v1/social/me': FakeAnswer.json(me),
  'PUT /v1/social/profile': FakeAnswer.json(_meJoined),
  'POST /v1/social/media': FakeAnswer.json({'id': 'm1'}),
  'POST /v1/social/posts': FakeAnswer.json({
    'id': 'p1',
    'status': 'in_review',
    'scan': 'clean',
  }),
  'GET /v1/social/posts/mine': FakeAnswer.json({'posts': mine}),
  'DELETE /v1/social/profile': FakeAnswer.json({'joined': false}),
  'DELETE /v1/social/posts/p1': FakeAnswer.json({
    'id': 'p1',
    'status': 'withdrawn',
  }),
};

Widget host({
  required Dish dish,
  ShowcasePhotoPicker? pickPhoto,
  CloudSyncPolicy? policy,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder:
            (context, _) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed:
                      () => showShareToShowcase(
                        context,
                        dish,
                        api: api,
                        policy: policy,
                        pickPhoto: pickPhoto,
                        prepare: (bytes) async => prepareShowcaseJpeg(bytes),
                      ),
                  child: const Text('open'),
                ),
              ),
            ),
      ),
      GoRoute(
        path: '/community/my-posts',
        builder: (context, _) => MyPostsScreen(api: api),
      ),
    ],
  );
  return MaterialApp.router(
    routerConfig: router,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  );
}

Future<void> pumpHost(
  WidgetTester tester, {
  ShowcasePhotoPicker? pickPhoto,
  CloudSyncPolicy? policy,
  Dish? forDish,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    host(dish: forDish ?? dish, pickPhoto: pickPhoto, policy: policy),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> openShareSheet(
  WidgetTester tester, {
  Object me = _meJoined,
  CloudSyncPolicy? policy,
  ShowcasePhotoPicker? pickPhoto,
}) async {
  await setUpApi(answersFor(me));
  await pumpHost(
    tester,
    policy:
        policy ??
        CloudSyncPolicy(source: _Connectivity([ConnectivityResult.wifi])),
    pickPhoto: pickPhoto ?? (_) async => jpeg(),
  );
}

Future<void> addPhotoAndRights(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('shareAddPhoto')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('shareRights')));
  await tester.tap(find.byKey(const Key('shareRights')));
  await tester.pumpAndSettle();
}

Future<void> share(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('shareSubmit')));
  await tester.tap(find.byKey(const Key('shareSubmit')));
  await tester.pumpAndSettle();
}

Map<String, dynamic> get lastSubmit =>
    _json(client.requestsTo('/v1/social/posts').last);

bool shareEnabled(WidgetTester tester) =>
    tester
        .widget<ElevatedButton>(find.byKey(const Key('shareSubmit')))
        .onPressed !=
    null;

void main() {
  late IntegrityTokenSource previous;
  setUp(() {
    previous = PlayIntegrityService.instance;
    PlayIntegrityService.instance = _NoIntegrity();
  });
  tearDown(() => PlayIntegrityService.instance = previous);

  testWidgets('the share entry is not shown while the community is off', (
    tester,
  ) async {
    // The menu entries are read from the button instead of opening the popup:
    // the test font makes the existing rows overflow.
    Future<List<String>> menuValues({required bool on}) async {
      SharedPreferences.setMockInitialValues({
        CommunitySettings.enabledKey: on,
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MealsScreen(dishService: _StubDishService([dish])),
        ),
      );
      await tester.pumpAndSettle();
      final finder = find.byType(PopupMenuButton<String>);
      final button = tester.widget<PopupMenuButton<String>>(finder.first);
      final entries = button.itemBuilder(tester.element(finder.first));
      return [
        for (final entry in entries)
          if (entry is PopupMenuItem<String>) entry.value!,
      ];
    }

    final off = await menuValues(on: false);
    expect(off, isNot(contains('shareToCommunity')));
    expect(off, contains('share'));
    await tester.pumpWidget(const SizedBox());
    expect(await menuValues(on: true), contains('shareToCommunity'));
  });

  testWidgets(
    'someone who cannot submit sees the paused message and no Share button',
    (tester) async {
      await openShareSheet(tester, me: _mePaused);
      expect(find.text(l10n.sharePausedText), findsOneWidget);
      expect(find.byKey(const Key('shareSubmit')), findsNothing);
      expect(client.requestsTo('/v1/social/posts'), isEmpty);
    },
  );

  testWidgets(
    'joining needs handle, name, the rules box and "I am 16 or older"; No is as easy as Yes',
    (tester) async {
      await openShareSheet(tester, me: _meNew);
      bool enabled() =>
          tester
              .widget<ElevatedButton>(find.byKey(const Key('joinSubmit')))
              .onPressed !=
          null;
      expect(enabled(), isFalse);
      await tester.enterText(find.byKey(const Key('joinHandle')), 'Mike_99');
      await tester.enterText(find.byKey(const Key('joinDisplayName')), 'Mike');
      await tester.tap(find.byKey(const Key('joinRules')));
      await tester.pump();
      // Rules ticked, age not answered yet.
      expect(enabled(), isFalse);
      // "No" is one tap like "Yes" and ends in a clear message.
      await tester.tap(find.byKey(const Key('joinAgeNo')));
      await tester.pump();
      expect(find.text(l10n.joinUnderAge), findsOneWidget);
      expect(enabled(), isFalse);
      await tester.tap(find.byKey(const Key('joinAgeYes')));
      await tester.pump();
      expect(find.text(l10n.joinUnderAge), findsNothing);
      expect(enabled(), isTrue);
      expect(client.requestsTo('/v1/social/profile'), isEmpty);

      await tester.ensureVisible(find.byKey(const Key('joinSubmit')));
      await tester.tap(find.byKey(const Key('joinSubmit')));
      await tester.pumpAndSettle();
      final body = _json(client.requestsTo('/v1/social/profile').single);
      expect(body['handle'], 'mike_99');
      expect(body['display_name'], 'Mike');
      expect(body['age_16'], isTrue);
      expect(body['rules_version'], '2026-12-22');
      expect(body['avatar'], startsWith('tilli-'));
      // The share sheet follows the join.
      expect(find.byKey(const Key('shareSubmit')), findsOneWidget);
    },
  );

  testWidgets('a handle the server forbids is refused before any request', (
    tester,
  ) async {
    await openShareSheet(tester, me: _meNew);
    await tester.enterText(find.byKey(const Key('joinHandle')), '9x');
    await tester.enterText(find.byKey(const Key('joinDisplayName')), 'Mike');
    await tester.tap(find.byKey(const Key('joinRules')));
    await tester.tap(find.byKey(const Key('joinAgeYes')));
    await tester.pump();
    expect(find.text(l10n.joinHandleInvalid), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(find.byKey(const Key('joinSubmit')))
          .onPressed,
      isNull,
    );
  });

  testWidgets(
    'the nutrition switch is visible and on; off removes every nutrition key from what is sent',
    (tester) async {
      await openShareSheet(tester);
      expect(
        tester
            .widget<Switch>(find.byKey(const Key('shareIncludeNutrition')))
            .value,
        isTrue,
      );
      await addPhotoAndRights(tester);
      await tester.ensureVisible(
        find.byKey(const Key('shareIncludeNutrition')),
      );
      await tester.tap(find.byKey(const Key('shareIncludeNutrition')));
      await tester.pumpAndSettle();
      await share(tester);
      expect(jsonEncode(lastSubmit['payload']), isNot(contains('nutrition')));
      expect(lastSubmit['include_nutrition'], isFalse);
      expect(lastSubmit['rights_confirmed'], isTrue);
      expect(lastSubmit['audience'], 'everyone');
    },
  );

  testWidgets('with the switch on, nutrition is sent', (tester) async {
    await openShareSheet(tester);
    await addPhotoAndRights(tester);
    await share(tester);
    expect(jsonEncode(lastSubmit['payload']), contains('nutrition'));
    expect(lastSubmit['include_nutrition'], isTrue);
    expect(lastSubmit['media_id'], 'm1');
  });

  testWidgets('dish_ref is an opaque 32 hex string, never the dish id', (
    tester,
  ) async {
    await openShareSheet(tester);
    await addPhotoAndRights(tester);
    await share(tester);
    final ref = lastSubmit['dish_ref'] as String;
    expect(ref, matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(ref, isNot(contains(dish.id)));
    expect(jsonEncode(lastSubmit), isNot(contains(dish.id)));
  });

  testWidgets(
    'Share stays disabled without a photo and without the rights box',
    (tester) async {
      await openShareSheet(tester);
      expect(shareEnabled(tester), isFalse);
      await tester.tap(find.byKey(const Key('shareAddPhoto')));
      await tester.pumpAndSettle();
      expect(shareEnabled(tester), isFalse);
      await tester.ensureVisible(find.byKey(const Key('shareRights')));
      await tester.tap(find.byKey(const Key('shareRights')));
      await tester.pumpAndSettle();
      expect(shareEnabled(tester), isTrue);
      await tester.tap(find.byKey(const Key('shareRights')));
      await tester.pumpAndSettle();
      expect(shareEnabled(tester), isFalse);
    },
  );

  testWidgets('the preview card is built from the payload that is sent', (
    tester,
  ) async {
    await openShareSheet(tester);
    await addPhotoAndRights(tester);
    await tester.enterText(find.byKey(const Key('shareCaption')), 'Warm');
    await tester.pumpAndSettle();
    final preview = find.byKey(const Key('sharePreview'));
    expect(
      find.descendant(of: preview, matching: find.text('Linsen-Dal')),
      findsOneWidget,
    );
    // 700 kcal for 2 servings is 350 per serving, as in the payload.
    expect(
      find.descendant(of: preview, matching: find.textContaining('350 kcal')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('shareIncludeNutrition')));
    await tester.tap(find.byKey(const Key('shareIncludeNutrition')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: preview,
        matching: find.text(l10n.communityNoAmounts),
      ),
      findsOneWidget,
    );
    await share(tester);
    expect((lastSubmit['payload'] as Map)['caption'], 'Warm');
  });

  testWidgets('the public-profile line is shown', (tester) async {
    await openShareSheet(tester);
    expect(
      find.text('Public posts also appear on your public profile page.'),
      findsOneWidget,
    );
    expect(find.text(l10n.shareAudienceEveryone), findsOneWidget);
  });

  testWidgets('on mobile data the upload waits for "use mobile data once"', (
    tester,
  ) async {
    await openShareSheet(
      tester,
      policy: CloudSyncPolicy(
        source: _Connectivity([ConnectivityResult.mobile]),
      ),
    );
    await addPhotoAndRights(tester);
    await share(tester);
    expect(client.requestsTo('/v1/social/media'), isEmpty);
    expect(find.byKey(const Key('shareUseMobileOnce')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('shareUseMobileOnce')));
    await tester.tap(find.byKey(const Key('shareUseMobileOnce')));
    await tester.pumpAndSettle();
    expect(client.requestsTo('/v1/social/media'), hasLength(1));
    expect(client.requestsTo('/v1/social/posts'), hasLength(1));
    // The permission was for this once only.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(CloudSyncPolicy.mobileDataKey), isNot(true));
  });

  testWidgets(
    'a use-mobile-data tap that did nothing does not skip the check later',
    (tester) async {
      await openShareSheet(
        tester,
        policy: CloudSyncPolicy(
          source: _Connectivity([ConnectivityResult.mobile]),
        ),
      );
      await addPhotoAndRights(tester);
      await share(tester);
      expect(find.byKey(const Key('shareUseMobileOnce')), findsOneWidget);
      // Untick the rights box: "use once" now returns early without sending.
      await tester.ensureVisible(find.byKey(const Key('shareRights')));
      await tester.tap(find.byKey(const Key('shareRights')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('shareUseMobileOnce')));
      await tester.tap(find.byKey(const Key('shareUseMobileOnce')));
      await tester.pumpAndSettle();
      expect(client.requestsTo('/v1/social/media'), isEmpty);
      await tester.tap(find.byKey(const Key('shareRights')));
      await tester.pumpAndSettle();
      await share(tester);
      expect(client.requestsTo('/v1/social/media'), isEmpty);
      expect(find.byKey(const Key('shareUseMobileOnce')), findsOneWidget);
    },
  );

  testWidgets(
    'someone who cannot join sees the paused message before any join form',
    (tester) async {
      await openShareSheet(tester, me: _meCannotJoin);
      expect(find.text(l10n.sharePausedText), findsOneWidget);
      expect(find.byKey(const Key('joinSubmit')), findsNothing);
      expect(find.byKey(const Key('joinHandle')), findsNothing);
      expect(client.requestsTo('/v1/social/profile'), isEmpty);
    },
  );

  testWidgets('offline, nothing is uploaded and the user is told', (
    tester,
  ) async {
    await openShareSheet(
      tester,
      policy: CloudSyncPolicy(source: _Connectivity([ConnectivityResult.none])),
    );
    await addPhotoAndRights(tester);
    await share(tester);
    expect(client.requestsTo('/v1/social/media'), isEmpty);
    expect(find.text(l10n.shareOffline), findsOneWidget);
  });

  testWidgets(
    'a photo that cannot be decoded shows an error and uploads nothing',
    (tester) async {
      await openShareSheet(
        tester,
        pickPhoto: (_) async => Uint8List.fromList([1, 2, 3, 4]),
      );
      await tester.tap(find.byKey(const Key('shareAddPhoto')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.sharePhotoUnreadable), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('shareRights')));
      await tester.tap(find.byKey(const Key('shareRights')));
      await tester.pumpAndSettle();
      expect(shareEnabled(tester), isFalse);
      expect(client.requestsTo('/v1/social/media'), isEmpty);
    },
  );

  testWidgets('a server refusal shows its own friendly message', (
    tester,
  ) async {
    await openShareSheet(tester);
    client.answers['POST /v1/social/posts'] = FakeAnswer.json({
      'error': {'code': 'platepal_post_exists', 'message': 'dup'},
    }, status: 409);
    await addPhotoAndRights(tester);
    await share(tester);
    expect(find.text(l10n.showcaseErrPostExists), findsOneWidget);
    expect(find.text(l10n.shareSentTitle), findsNothing);
  });

  testWidgets(
    'after sharing: "Sent for review" and the post is in My posts as In review',
    (tester) async {
      await openShareSheet(tester);
      client.answers['GET /v1/social/posts/mine'] = FakeAnswer.json({
        'posts': [
          {
            'id': 'p1',
            'status': 'in_review',
            'scan': 'clean',
            'title': 'Linsen-Dal',
            'created_at': '2026-12-22T10:00:00Z',
          },
        ],
      });
      await addPhotoAndRights(tester);
      await share(tester);
      expect(find.text(l10n.shareSentTitle), findsOneWidget);
      expect(find.text(l10n.shareSentText), findsOneWidget);
      await tester.tap(find.text(l10n.shareOpenMyPosts));
      await tester.pumpAndSettle();
      expect(find.byType(MyPostsScreen), findsOneWidget);
      expect(find.text('Linsen-Dal'), findsOneWidget);
      expect(find.text(l10n.communityStatusInReview), findsOneWidget);
    },
  );

  group('My posts', () {
    Future<void> pumpMine(
      WidgetTester tester,
      List<Map<String, dynamic>> posts,
    ) async {
      await setUpApi(answersFor(_meJoined, mine: posts));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 2400);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MyPostsScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'shows the status chips, the statement of reasons for a rejected post, and Delete',
      (tester) async {
        await pumpMine(tester, [
          {'id': 'p1', 'status': 'in_review', 'scan': 'clean', 'title': 'A'},
          {'id': 'p2', 'status': 'published', 'scan': 'clean', 'title': 'B'},
          {
            'id': 'p3',
            'status': 'rejected',
            'scan': 'clean',
            'title': 'C',
            'statement': {
              'restriction': 'not_published',
              'ground': 'Not a meal',
              'clause': 'Rules, section 2',
              'facts': 'The photo shows a bicycle.',
              'redress_until': '2027-06-22T00:00:00Z',
              'automated_detection': true,
              'automated_decision': false,
            },
          },
          {'id': 'p4', 'status': 'removed', 'scan': 'clean', 'title': 'D'},
        ]);
        expect(find.text(l10n.communityStatusInReview), findsOneWidget);
        expect(find.text(l10n.myPostsStatusPublic), findsOneWidget);
        expect(find.text(l10n.communityStatusRejected), findsOneWidget);
        expect(find.text(l10n.communityStatusRemoved), findsOneWidget);
        expect(find.text('Not a meal'), findsOneWidget);
        expect(find.text('Rules, section 2'), findsOneWidget);
        expect(find.text('The photo shows a bicycle.'), findsOneWidget);
        expect(find.textContaining('2027'), findsOneWidget);
        expect(find.text(l10n.myPostsAutomatedYes), findsOneWidget);
        expect(find.text(l10n.myPostsDecidedByPerson), findsOneWidget);
        expect(find.text(l10n.myPostsRedressComplaint), findsOneWidget);
        expect(find.textContaining('info@plate-pal.de'), findsOneWidget);
        expect(find.text(l10n.myPostsRedressOutOfCourt), findsOneWidget);
        expect(find.text(l10n.myPostsRedressCourt), findsOneWidget);
        expect(find.byKey(const Key('myPostDelete_p1')), findsOneWidget);

        await tester.tap(find.byKey(const Key('myPostDelete_p1')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('myPostDeleteConfirm')));
        await tester.pumpAndSettle();
        expect(client.requestsTo('/v1/social/posts/p1').last.method, 'DELETE');
        expect(find.text('A'), findsNothing);
      },
    );

    testWidgets('an empty list says so', (tester) async {
      await pumpMine(tester, const []);
      expect(find.text(l10n.myPostsEmpty), findsOneWidget);
    });

    testWidgets(
      'leaving deletes the profile on the server, then turns the community off and clears local traces',
      (tester) async {
        await setUpApi(answersFor(_meJoined));
        SharedPreferences.setMockInitialValues({
          CommunitySettings.enabledKey: true,
        });
        final salted = await showcaseDishRef('d1');
        expect(salted, isNotEmpty);
        var cleared = false;
        final store = _SpyStore(() => cleared = true);
        final router = GoRouter(
          initialLocation: '/mine',
          routes: [
            GoRoute(path: '/', builder: (_, _) => const Text('home')),
            GoRoute(
              path: '/mine',
              builder: (_, _) => MyPostsScreen(api: api, store: store),
            ),
          ],
        );
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('myPostsMenu')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.myPostsLeave));
        await tester.pumpAndSettle();
        // The text says plainly what goes and what stays.
        expect(find.text(l10n.myPostsLeaveText), findsOneWidget);
        expect(l10n.myPostsLeaveText, contains('all your posts'));
        expect(l10n.myPostsLeaveText, contains('account'));
        expect(client.requestsTo('/v1/social/profile'), isEmpty);
        await tester.tap(find.byKey(const Key('myPostsLeaveConfirm')));
        await tester.pumpAndSettle();
        expect(client.requestsTo('/v1/social/profile').single.method, 'DELETE');
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(CommunitySettings.enabledKey), isFalse);
        expect(prefs.getString('community_dish_ref_salt'), isNull);
        expect(cleared, isTrue);
        expect(find.text('home'), findsOneWidget);
      },
    );

    testWidgets('a failed leave changes nothing', (tester) async {
      await setUpApi(answersFor(_meJoined));
      client.answers['DELETE /v1/social/profile'] = FakeAnswer.json({
        'error': {'code': 'platepal_error', 'message': 'x'},
      }, status: 500);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MyPostsScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('myPostsMenu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.myPostsLeave));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('myPostsLeaveConfirm')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.myPostsLeaveFailed), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(CommunitySettings.enabledKey), isTrue);
    });

    testWidgets('Turn off says that the posts stay', (tester) async {
      expect(l10n.myPostsTurnOffText, contains('stay'));
      expect(l10n.myPostsTurnOffText, contains('Leave community'));
    });

    testWidgets('turning the community off is confirmed and stored', (
      tester,
    ) async {
      await setUpApi(answersFor(_meJoined));
      final router = GoRouter(
        initialLocation: '/mine',
        routes: [
          GoRoute(path: '/', builder: (_, _) => const Text('home')),
          GoRoute(path: '/mine', builder: (_, _) => MyPostsScreen(api: api)),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('myPostsMenu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.myPostsTurnOff));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('myPostsTurnOffConfirm')));
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(CommunitySettings.enabledKey), isFalse);
      expect(find.text('home'), findsOneWidget);
    });
  });

  testWidgets(
    'the dish form offers the share entry only while the community is on',
    (tester) async {
      Future<void> pumpForm({required bool on}) async {
        SharedPreferences.setMockInitialValues({
          CommunitySettings.enabledKey: on,
        });
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: DishCreateScreenAdvanced(dish: dish),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpForm(on: false);
      expect(find.byKey(const Key('dishFormShareToCommunity')), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await pumpForm(on: true);
      expect(find.byKey(const Key('dishFormShareToCommunity')), findsOneWidget);
    },
  );

  group('prepareShowcaseJpeg', () {
    img.Image decode(Uint8List bytes) => img.decodeJpg(bytes)!;

    test('crops to 4:3 and caps the long edge at 1600', () {
      var out = decode(prepareShowcaseJpeg(jpeg(width: 4000, height: 3000)));
      expect((out.width, out.height), (1600, 1200));
      out = decode(prepareShowcaseJpeg(jpeg(width: 3000, height: 3000)));
      expect((out.width, out.height), (1600, 1200));
      out = decode(prepareShowcaseJpeg(jpeg(width: 3000, height: 4000)));
      expect((out.width, out.height), (1600, 1200));
    });

    test('never enlarges a small photo', () {
      final out = decode(prepareShowcaseJpeg(jpeg(width: 800, height: 600)));
      expect((out.width, out.height), (800, 600));
    });

    test('strips metadata and stays below 3 MiB', () {
      final source = img.Image(width: 1000, height: 750);
      source.exif.imageIfd['Make'] = 'SecretCam';
      source.exif.gpsIfd.gpsLatitude = 52.5;
      final bytes = Uint8List.fromList(img.encodeJpg(source));
      expect(utf8.decode(bytes, allowMalformed: true), contains('SecretCam'));
      final out = prepareShowcaseJpeg(bytes);
      expect(
        utf8.decode(out, allowMalformed: true),
        isNot(contains('SecretCam')),
      );
      expect(decode(out).exif.isEmpty, isTrue);
      expect(out.length, lessThanOrEqualTo(3 * 1024 * 1024));
    });

    test('bytes that are no image throw a FormatException', () {
      expect(
        () => prepareShowcaseJpeg(Uint8List.fromList([1, 2, 3])),
        throwsFormatException,
      );
    });
  });

  group('dish_ref', () {
    test(
      'is stable per install, 32 hex, and differs between installs',
      () async {
        SharedPreferences.setMockInitialValues({});
        final first = await showcaseDishRef('1700000000000');
        expect(first, matches(RegExp(r'^[0-9a-f]{32}$')));
        expect(await showcaseDishRef('1700000000000'), first);
        expect(await showcaseDishRef('1700000000001'), isNot(first));
        SharedPreferences.setMockInitialValues({});
        expect(await showcaseDishRef('1700000000000'), isNot(first));
      },
    );
  });

  group('messages', () {
    test('every payload error has its own friendly text', () {
      final texts = {
        for (final error in PostPayloadError.values)
          payloadErrorMessage(l10n, error),
      };
      expect(texts, hasLength(PostPayloadError.values.length));
      expect(texts.every((text) => text.isNotEmpty), isTrue);
      expect(
        payloadErrorMessage(l10n, PostPayloadError.containsLink),
        allOf(contains('link'), contains('e-mail'), contains('phone')),
      );
    });

    test('server codes map to texts, unknown ones to a generic text', () {
      const codes = [
        'platepal_image_too_large',
        'platepal_bad_image',
        'platepal_showcase_rate_limit',
        'platepal_post_limit',
        'platepal_showcase_paused',
        'platepal_profile_required',
        'platepal_post_exists',
        'platepal_handle_taken',
        'platepal_rules_required',
        'platepal_bad_post',
      ];
      final texts = {
        for (final code in codes)
          showcaseErrorMessage(
            l10n,
            ShowcaseException(code, 400, 'raw english'),
          ),
      };
      expect(texts, hasLength(codes.length));
      expect(texts, isNot(contains('raw english')));
      expect(
        showcaseErrorMessage(l10n, const ShowcaseException('weird', 500)),
        l10n.showcaseErrGeneric,
      );
    });
  });
}
