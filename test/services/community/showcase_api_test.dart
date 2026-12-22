import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:platepal_tracker/models/showcase_post.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/community/community_settings.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:platepal_tracker/services/community/showcase_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/recording_http_client.dart';

Map<String, dynamic> postJson({
  String id = 'abcdefghijkl',
  bool nutrition = true,
}) => {
  'id': id,
  'origin': 'tracker',
  'lang': 'de',
  'title': 'Linsensuppe',
  'caption': 'Warm und einfach',
  'servings': 4,
  'category': 'Soup',
  'ingredients': [
    {
      'name': 'Linsen',
      'amount': 250,
      'unit': 'g',
      if (nutrition)
        'nutrition': {'calories': 850, 'protein': 60, 'carbs': 150, 'fat': 5},
      'barcode': null,
      'future_field': 1,
    },
    {'name': 'Salz', 'amount': 1, 'unit': 'Prise'},
  ],
  if (nutrition)
    'nutrition': {'calories': 1200, 'protein': 70, 'carbs': 200, 'fat': 10},
  'author': {
    'public_id': 'mike',
    'name': 'Mike',
    'avatar': null,
    'kind': 'operator',
    'badge': 'x',
  },
  'image': {
    'card': 'https://tracker.plate-pal.de/v1/media/m/card',
    'full': 'https://tracker.plate-pal.de/v1/media/m/full',
    'og': 'https://tracker.plate-pal.de/v1/media/m/og',
    'width': 1280,
    'height': 960,
    'colour': '#a1b2c3',
  },
  'published_at': '2026-12-22T10:00:00Z',
  'stats': {'imports': 3, 'likes': 9},
  'can': ['like', 'report'],
  'future_object': {'a': 1},
};

Future<ShowcaseApi> apiWith(
  RecordingHttpClient client, {
  bool on = true,
}) async {
  SharedPreferences.setMockInitialValues({CommunitySettings.enabledKey: on});
  return ShowcaseApi(httpClient: client);
}

void main() {
  test(
    'every call throws CommunityDisabledException and sends nothing while the community is off',
    () async {
      final client = RecordingHttpClient();
      final api = await apiWith(client, on: false);
      for (final call in <Future<void> Function()>[
        () => api.feed(),
        () => api.post('abcdefghijkl'),
        () => api.author('mike'),
        () => api.markImported('abcdefghijkl'),
      ]) {
        await expectLater(call(), throwsA(isA<CommunityDisabledException>()));
      }
      expect(client.requests, isEmpty);
    },
  );

  test('the switch is off by default', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await const CommunitySettings().enabled(), isFalse);
    final api = ShowcaseApi(httpClient: RecordingHttpClient());
    await expectLater(api.feed(), throwsA(isA<CommunityDisabledException>()));
  });

  test(
    'post(userAskedForThisPost: true) fetches exactly that one post while off',
    () async {
      final client = RecordingHttpClient({
        '/v1/showcase/posts/abcdefghijkl': FakeAnswer.json(postJson()),
      });
      final api = await apiWith(client, on: false);
      final post = await api.post('abcdefghijkl', userAskedForThisPost: true);
      expect(post.title, 'Linsensuppe');
      expect(client.requests, hasLength(1));
      expect(client.requests.single.path, '/v1/showcase/posts/abcdefghijkl');
      await expectLater(api.feed(), throwsA(isA<CommunityDisabledException>()));
      expect(client.requests, hasLength(1));
    },
  );

  test(
    'a report on a link-opened post is allowed while off and carries the bearer instead of name and e-mail',
    () async {
      final client = RecordingHttpClient({
        '/v1/reports': FakeAnswer.json({'ok': true}),
      });
      final api = await apiWith(client, on: false);
      const draft = ReportDraft(
        targetType: 'post',
        targetId: 'abcdefghijkl',
        category: 'not_food',
        goodFaith: true,
        explanation: ' bad ',
        name: 'Ann',
        email: 'a@b.de',
      );
      await api.report(draft, openedFromLink: true);
      await api.report(draft, bearer: 'tok', openedFromLink: true);
      final anonymous = client.sent[0] as http.Request;
      final signedIn = client.sent[1] as http.Request;
      expect(anonymous.body, contains('"name":"Ann"'));
      expect(anonymous.body, contains('"good_faith":true'));
      expect(anonymous.body, contains('"explanation":"bad"'));
      expect(anonymous.headers.containsKey('Authorization'), isFalse);
      expect(signedIn.headers['Authorization'], 'Bearer tok');
      expect(signedIn.body, isNot(contains('Ann')));
      expect(signedIn.body, isNot(contains('a@b.de')));
    },
  );

  test(
    'a report without the good-faith statement is refused and sends nothing',
    () async {
      final client = RecordingHttpClient({
        '/v1/reports': FakeAnswer.json({'ok': true}),
      });
      final api = await apiWith(client);
      await expectLater(
        api.report(
          const ReportDraft(
            targetType: 'post',
            targetId: 'abcdefghijkl',
            category: 'not_food',
            goodFaith: false,
          ),
        ),
        throwsA(
          isA<ShowcaseException>().having(
            (e) => e.code,
            'code',
            'platepal_good_faith_required',
          ),
        ),
      );
      expect(client.requests, isEmpty);
    },
  );

  test('while off, a report needs openedFromLink and a post target', () async {
    final client = RecordingHttpClient({
      '/v1/reports': FakeAnswer.json({'ok': true}),
    });
    final api = await apiWith(client, on: false);
    ReportDraft draft(String type) => ReportDraft(
      targetType: type,
      targetId: 'abcdefghijkl',
      category: 'not_food',
      goodFaith: true,
    );
    await expectLater(
      api.report(draft('post')),
      throwsA(isA<CommunityDisabledException>()),
    );
    await expectLater(
      api.report(draft('profile'), openedFromLink: true),
      throwsA(isA<CommunityDisabledException>()),
    );
    expect(client.requests, isEmpty);
    await api.report(draft('post'), openedFromLink: true);
    expect(client.requestsTo('/v1/reports'), hasLength(1));
    // With the community on, profile reports work.
    final on = await apiWith(client);
    await on.report(draft('profile'));
    expect(client.requestsTo('/v1/reports'), hasLength(2));
  });

  test('feed parses the documented object and ignores unknown keys', () async {
    final client = RecordingHttpClient({
      '/v1/showcase/posts': FakeAnswer.json({
        'posts': [postJson()],
        'next_cursor': 'abc',
        'extra': true,
      }),
    });
    final api = await apiWith(client);
    final page = await api.feed(cursor: 'c1', lang: 'de', origin: 'tracker');
    expect(client.requests.single.queryParameters, {
      'cursor': 'c1',
      'lang': 'de',
      'origin': 'tracker',
    });
    expect(page.nextCursor, 'abc');
    final post = page.posts.single;
    expect(post.id, 'abcdefghijkl');
    expect(post.servings, 4);
    expect(post.author.publicId, 'mike');
    expect(post.author.kind, 'operator');
    expect(post.image!.card, endsWith('/card'));
    expect(post.image!.width, 1280);
    expect(post.image!.colour, '#a1b2c3');
    expect(post.imports, 3);
    expect(post.publishedAt, DateTime.utc(2026, 12, 22, 10));
    expect(post.ingredients, hasLength(2));
    expect(post.ingredients.first.nutrition!.calories, 850);
    expect(post.nutrition!.calories, 1200);
    expect(post.ingredients.map((i) => i.id).toSet(), hasLength(2));
  });

  test('a last page has a null cursor', () async {
    final client = RecordingHttpClient({
      '/v1/showcase/posts': FakeAnswer.json({'posts': [], 'next_cursor': null}),
    });
    final page = await (await apiWith(client)).feed();
    expect(page.posts, isEmpty);
    expect(page.nextCursor, isNull);
  });

  test('author page parses author, count and posts', () async {
    final client = RecordingHttpClient({
      '/v1/showcase/authors/mike': FakeAnswer.json({
        'author': {
          'public_id': 'mike',
          'name': 'Mike',
          'avatar': null,
          'kind': 'user',
        },
        'count': 7,
        'posts': [postJson()],
        'next_cursor': null,
      }),
    });
    final page = await (await apiWith(client)).author('mike');
    expect(page.count, 7);
    expect(page.author.name, 'Mike');
    expect(page.posts, hasLength(1));
  });

  test(
    'a post without nutrition has null nutrition on dish and ingredients',
    () async {
      final client = RecordingHttpClient({
        '/v1/showcase/posts/abcdefghijkl': FakeAnswer.json(
          postJson(nutrition: false),
        ),
      });
      final post = await (await apiWith(client)).post('abcdefghijkl');
      expect(post.nutrition, isNull);
      expect(post.ingredients.every((i) => i.nutrition == null), isTrue);
    },
  );

  test('markImported posts to the counter', () async {
    final client = RecordingHttpClient({
      '/v1/showcase/posts/abcdefghijkl/imported': FakeAnswer.json({
        'imports': 4,
      }),
    });
    await (await apiWith(client)).markImported('abcdefghijkl');
    expect(
      client.requestsTo('/v1/showcase/posts/abcdefghijkl/imported'),
      hasLength(1),
    );
    expect(client.sent.single.method, 'POST');
  });

  test(
    '410 becomes ShowcaseGoneException, 429 a ShowcaseException with the code',
    () async {
      final client = RecordingHttpClient({
        '/v1/showcase/posts/gone00000000': FakeAnswer.json({
          'error': {'code': 'platepal_post_gone', 'message': 'Gone'},
        }, status: 410),
        '/v1/showcase/posts': FakeAnswer.json({
          'error': {
            'code': 'platepal_showcase_rate_limit',
            'message': 'Slow down',
          },
        }, status: 429),
        '/v1/showcase/posts/missing00000': FakeAnswer.json({
          'error': {'code': 'platepal_post_not_found'},
        }, status: 404),
      });
      final api = await apiWith(client);
      await expectLater(
        api.post('gone00000000'),
        throwsA(isA<ShowcaseGoneException>()),
      );
      await expectLater(
        api.feed(),
        throwsA(
          isA<ShowcaseException>()
              .having((e) => e.code, 'code', 'platepal_showcase_rate_limit')
              .having((e) => e.status, 'status', 429),
        ),
      );
      await expectLater(
        api.post('missing00000'),
        throwsA(
          isA<ShowcaseException>().having(
            (e) => e.isNotFound,
            'isNotFound',
            isTrue,
          ),
        ),
      );
    },
  );

  test(
    'malformed JSON and a missing id throw ShowcaseException, not a TypeError',
    () async {
      final noId = postJson()..remove('id');
      final client = RecordingHttpClient({
        '/v1/showcase/posts': FakeAnswer(200, '<html>'),
        '/v1/showcase/posts/noid00000000': FakeAnswer.json(noId),
        '/v1/showcase/posts/list00000000': FakeAnswer.json([1, 2]),
        '/v1/showcase/posts/badauthor0000': FakeAnswer.json(
          postJson()..['author'] = 'x',
        ),
      });
      final api = await apiWith(client);
      for (final call in <Future<Object?> Function()>[
        () => api.feed(),
        () => api.post('noid00000000'),
        () => api.post('list00000000'),
        () => api.post('badauthor0000'),
      ]) {
        await expectLater(
          call(),
          throwsA(
            isA<ShowcaseException>().having(
              (e) => e.code,
              'code',
              'platepal_bad_response',
            ),
          ),
        );
      }
    },
  );

  test('a non-finite or negative number does not reach the post', () {
    final json = postJson();
    (json['ingredients'] as List).first['amount'] = double.nan;
    json['servings'] = -3;
    final post = ShowcasePost.fromJson(json);
    expect(post.ingredients.first.amount, 0);
    expect(post.servings, 1);
  });

  test(
    'the recorder sees community traffic once the community is on',
    () async {
      final client = RecordingHttpClient({
        '/v1/showcase/posts': FakeAnswer.json({
          'posts': [],
          'next_cursor': null,
        }),
      });
      await (await apiWith(client)).feed();
      expect(client.communityRequests, hasLength(1));
      expect(client.requestsTo('/v1/showcase/*'), hasLength(1));
    },
  );

  group('hostile JSON', () {
    Future<void> expectBad(Map<String, dynamic> json) async {
      final client = RecordingHttpClient({
        '/v1/showcase/posts/abcdefghijkl': FakeAnswer(200, jsonEncode(json)),
      });
      await expectLater(
        (await apiWith(client)).post('abcdefghijkl'),
        throwsA(
          isA<ShowcaseException>().having(
            (e) => e.code,
            'code',
            'platepal_bad_response',
          ),
        ),
      );
    }

    test(
      'an overflowing number in stats does not escape as UnsupportedError',
      () async {
        final json = postJson();
        final client = RecordingHttpClient({
          '/v1/showcase/posts/abcdefghijkl': FakeAnswer(
            200,
            jsonEncode(json).replaceFirst('"imports":3', '"imports":1e999'),
          ),
        });
        final post = await (await apiWith(client)).post('abcdefghijkl');
        expect(post.imports, 0);
      },
    );

    test('image dimensions of 1e999 fall back instead of throwing', () async {
      final raw = jsonEncode(postJson())
          .replaceFirst('"width":1280', '"width":1e999')
          .replaceFirst('"height":960', '"height":-5');
      final client = RecordingHttpClient({
        '/v1/showcase/posts/abcdefghijkl': FakeAnswer(200, raw),
      });
      final post = await (await apiWith(client)).post('abcdefghijkl');
      expect(post.image!.width, 1);
      expect(post.image!.height, 1);
    });

    test('non-numeric, negative and huge nutrition values become 0', () {
      final json = postJson();
      json['nutrition'] = {
        'calories': 'x',
        'protein': -4,
        'carbs': 12,
        'fat': null,
      };
      (json['ingredients'] as List).first['nutrition'] = {
        'calories': [1],
        'fat': 3,
      };
      final post = ShowcasePost.fromJson(json);
      expect(post.nutrition!.calories, 0);
      expect(post.nutrition!.protein, 0);
      expect(post.nutrition!.carbs, 12);
      expect(post.ingredients.first.nutrition!.calories, 0);
      expect(post.ingredients.first.nutrition!.fat, 3);
    });

    test('a negative amount becomes 0', () {
      final json = postJson();
      (json['ingredients'] as List).first['amount'] = -250;
      expect(ShowcasePost.fromJson(json).ingredients.first.amount, 0);
    });

    test(
      'wrong types throw ShowcaseException from the API, not TypeError',
      () async {
        await expectBad(postJson()..['ingredients'] = [1]);
        await expectBad(postJson()..['author'] = {'public_id': 5, 'name': 'x'});
      },
    );
  });

  group('image and avatar trust', () {
    test('an image off the backend host or without https is no image', () {
      for (final url in [
        'http://tracker.plate-pal.de/v1/media/m/card',
        'https://evil.example/v1/media/m/card',
        'https://tracker.plate-pal.de.evil.example/x',
        'https://user@tracker.plate-pal.de/x',
        '//tracker.plate-pal.de/x',
        'javascript:alert(1)',
      ]) {
        final json = postJson();
        (json['image'] as Map)['card'] = url;
        final post = ShowcasePost.fromJson(json);
        expect(post.image, isNull, reason: url);
        expect(post.title, 'Linsensuppe');
      }
      final json = postJson();
      (json['image'] as Map)['full'] = 'https://evil.example/f';
      expect(ShowcasePost.fromJson(json).image, isNull);
    });

    test('a missing image object gives no image and the post still parses', () {
      expect(ShowcasePost.fromJson(postJson()..remove('image')).image, isNull);
      expect(ShowcasePost.fromJson(postJson()..['image'] = 'x').image, isNull);
    });

    test('the backend host is accepted and a bad colour is dropped', () {
      final json = postJson();
      (json['image'] as Map)['colour'] = 'red';
      final image = ShowcasePost.fromJson(json).image!;
      expect(image.card, startsWith('https://tracker.plate-pal.de/'));
      expect(image.colour, isNull);
    });

    test('an avatar is kept only when it is a known preset id', () {
      final json = postJson();
      (json['author'] as Map)['avatar'] = 'tilli-2';
      expect(ShowcasePost.fromJson(json).author.avatar, 'tilli-2');
      (json['author'] as Map)['avatar'] = 'https://evil.example/a.png';
      expect(ShowcasePost.fromJson(json).author.avatar, isNull);
    });
  });

  group('preview bearer', () {
    Future<ShowcaseApi> previewApi(
      RecordingHttpClient client, {
      required bool preview,
      bool signedIn = true,
    }) async {
      SharedPreferences.setMockInitialValues({
        CommunitySettings.enabledKey: true,
        CommunitySettings.showcasePreviewKey: preview,
      });
      SecureKeyStore.resetForTesting();
      FlutterSecureStorage.setMockInitialValues({
        if (signedIn) 'platepal_account_token': 'session-1',
      });
      return ShowcaseApi(
        httpClient: client,
        account: PlatePalAccountService(httpClient: client),
      );
    }

    final answers = {
      '/v1/showcase/posts': FakeAnswer.json({'posts': [], 'next_cursor': null}),
      '/v1/showcase/posts/abcdefghijkl': FakeAnswer.json(postJson()),
      '/v1/showcase/posts/abcdefghijkl/imported': FakeAnswer.json({
        'imports': 4,
      }),
      '/v1/showcase/authors/mike': FakeAnswer.json({
        'author': {'public_id': 'mike', 'name': 'Mike', 'kind': 'operator'},
        'count': 0,
        'posts': [],
        'next_cursor': null,
      }),
    };

    test('all four read calls carry the account bearer in preview', () async {
      final client = RecordingHttpClient(answers);
      final api = await previewApi(client, preview: true);
      await api.feed();
      await api.post('abcdefghijkl');
      await api.author('mike');
      await api.markImported('abcdefghijkl');
      expect(client.sent, hasLength(4));
      for (final request in client.sent) {
        expect(request.headers['Authorization'], 'Bearer session-1');
      }
    });

    test(
      'the reads stay anonymous when the server is not in preview',
      () async {
        final client = RecordingHttpClient(answers);
        final api = await previewApi(client, preview: false);
        await api.feed();
        await api.post('abcdefghijkl');
        await api.author('mike');
        await api.markImported('abcdefghijkl');
        for (final request in client.sent) {
          expect(request.headers.containsKey('Authorization'), isFalse);
        }
      },
    );

    test('in preview but signed out the reads are anonymous', () async {
      final client = RecordingHttpClient(answers);
      final api = await previewApi(client, preview: true, signedIn: false);
      await api.feed();
      expect(client.sent.single.headers.containsKey('Authorization'), isFalse);
    });

    test(
      'the feature-off answer is a ShowcaseException with its code',
      () async {
        final client = RecordingHttpClient({
          '/v1/showcase/posts': FakeAnswer.json({
            'error': {
              'code': 'platepal_showcase_off',
              'message': 'The showcase is switched off.',
            },
          }, status: 503),
        });
        final api = await previewApi(client, preview: false);
        await expectLater(
          api.feed(),
          throwsA(
            isA<ShowcaseException>()
                .having((e) => e.code, 'code', 'platepal_showcase_off')
                .having((e) => e.status, 'status', 503),
          ),
        );
      },
    );
  });
}
