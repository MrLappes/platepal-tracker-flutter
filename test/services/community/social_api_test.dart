import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/models/showcase_post.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/community/community_settings.dart';
import 'package:platepal_tracker/services/community/showcase_api.dart';
import 'package:platepal_tracker/services/community/social_api.dart';
import 'package:platepal_tracker/services/integrity/play_integrity_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/recording_http_client.dart';

class _Source implements IntegrityTokenSource {
  final bodies = <String>[];
  final byteBodies = <List<int>>[];

  @override
  Future<String?> tokenFor(String requestBody) async {
    bodies.add(requestBody);
    return 'tok-text';
  }

  @override
  Future<String?> tokenForBytes(List<int> requestBody) async {
    byteBodies.add(requestBody);
    return 'tok-bytes';
  }
}

Future<SocialApi> apiWith(
  RecordingHttpClient client, {
  bool on = true,
  bool signedIn = true,
}) async {
  SharedPreferences.setMockInitialValues({CommunitySettings.enabledKey: on});
  SecureKeyStore.resetForTesting();
  FlutterSecureStorage.setMockInitialValues({
    if (signedIn) 'platepal_account_token': 'session-1',
  });
  return SocialApi(
    httpClient: client,
    account: PlatePalAccountService(httpClient: client),
  );
}

const _me = {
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

void main() {
  late _Source source;
  late IntegrityTokenSource previous;

  setUp(() {
    source = _Source();
    previous = PlayIntegrityService.instance;
    PlayIntegrityService.instance = source;
  });
  tearDown(() => PlayIntegrityService.instance = previous);

  test('every call needs the community on and a session', () async {
    final client = RecordingHttpClient();
    final off = await apiWith(client, on: false);
    for (final call in <Future<void> Function()>[
      () => off.me(),
      () => off.saveProfile(
        handle: 'mike',
        displayName: 'Mike',
        avatar: 'tilli-1',
        locale: 'de',
        rulesVersion: '2026-12-22',
        age16: true,
      ),
      () => off.uploadMedia(Uint8List.fromList([1, 2, 3])),
      () => off.submitPost(
        payload: const {},
        mediaId: 'm',
        includeNutrition: true,
        rightsConfirmed: true,
      ),
      () => off.myPosts(),
      () => off.deletePost('abcdefghijkl'),
    ]) {
      await expectLater(call(), throwsA(isA<CommunityDisabledException>()));
    }
    expect(client.requests, isEmpty);

    final out = await apiWith(client, signedIn: false);
    await expectLater(
      out.me(),
      throwsA(
        isA<ShowcaseException>().having(
          (e) => e.code,
          'code',
          'platepal_login_required',
        ),
      ),
    );
    expect(client.requests, isEmpty);
  });

  test('can_join is read, and true when an older server omits it', () {
    expect(SocialMe.fromJson({..._me, 'can_join': false}).canJoin, isFalse);
    expect(SocialMe.fromJson({..._me, 'can_join': true}).canJoin, isTrue);
    expect(SocialMe.fromJson(_me).canJoin, isTrue);
  });

  test(
    'SocialMe reads the preview fields, missing means public and visible',
    () {
      final plain = SocialMe.fromJson(_me);
      expect((plain.showcasePreview, plain.canViewShowcase), (false, true));
      final blocked = SocialMe.fromJson({
        ..._me,
        'showcase_preview': true,
        'can_view_showcase': false,
      });
      expect((blocked.showcasePreview, blocked.canViewShowcase), (true, false));
    },
  );

  test('me remembers what the server said about the preview', () async {
    final client = RecordingHttpClient({
      'GET /v1/social/me': FakeAnswer.json({
        ..._me,
        'showcase_preview': true,
        'can_view_showcase': true,
      }),
    });
    final api = await apiWith(client);
    await api.me();
    expect(await const CommunitySettings().showcasePreview(), isTrue);
    expect(await const CommunitySettings().canViewShowcase(), isTrue);
  });

  test('me and saveProfile send the session and an integrity token', () async {
    final client = RecordingHttpClient({
      'GET /v1/social/me': FakeAnswer.json(_me),
      'PUT /v1/social/profile': FakeAnswer.json(_me),
    });
    final api = await apiWith(client);
    final me = await api.me();
    expect(me.joined, isTrue);
    expect(me.profile?.handle, 'mike');
    expect(client.sent.single.headers['Authorization'], 'Bearer session-1');

    await api.saveProfile(
      handle: 'mike',
      displayName: 'Mike',
      avatar: 'tilli-1',
      locale: 'de',
      rulesVersion: '2026-12-22',
      age16: true,
    );
    final put = client.requestsTo('/v1/social/profile').single;
    expect(put.headers[integrityHeader], 'tok-text');
    final body = jsonDecode((put as dynamic).body as String);
    expect(body, {
      'handle': 'mike',
      'display_name': 'Mike',
      'avatar': 'tilli-1',
      'locale': 'de',
      'rules_version': '2026-12-22',
      'age_16': true,
    });
    expect(source.bodies.single, (put as dynamic).body);
  });

  test(
    'submitPost sends audience everyone, rights_confirmed and the dish id as dish_ref',
    () async {
      final client = RecordingHttpClient({
        'POST /v1/social/posts': FakeAnswer.json({
          'id': 'abcdefghijkl',
          'status': 'in_review',
          'scan': 'queued',
          'content_hash': 'x',
        }),
      });
      final api = await apiWith(client);
      final post = await api.submitPost(
        payload: const {'v': 1, 'title': 'Dal'},
        mediaId: 'media-1',
        includeNutrition: false,
        rightsConfirmed: true,
        dishRef: 'dish-1',
      );
      expect(post.id, 'abcdefghijkl');
      expect(post.status, 'in_review');
      expect(post.title, 'Dal');
      final request = client.requestsTo('/v1/social/posts').single;
      expect(request.headers[integrityHeader], 'tok-text');
      expect(jsonDecode((request as dynamic).body as String), {
        'audience': 'everyone',
        'payload': {'v': 1, 'title': 'Dal'},
        'media_id': 'media-1',
        'include_nutrition': false,
        'rights_confirmed': true,
        'dish_ref': 'dish-1',
      });
    },
  );

  test('uploadMedia posts the raw bytes with image/jpeg', () async {
    final client = RecordingHttpClient({
      'POST /v1/social/media': FakeAnswer.json({
        'id': 'm' * 22,
        'width': 1280,
        'height': 960,
      }),
    });
    final api = await apiWith(client);
    final bytes = Uint8List.fromList([0xff, 0xd8, 0x00, 0xfe, 0xff]);
    expect(await api.uploadMedia(bytes), 'm' * 22);
    final request = client.requestsTo('/v1/social/media').single;
    expect(request.headers['Content-Type'], 'image/jpeg');
    expect(request.headers['Authorization'], 'Bearer session-1');
    expect(request.headers[integrityHeader], 'tok-bytes');
    expect((request as dynamic).bodyBytes, bytes);
    expect(source.byteBodies.single, bytes);
    expect(source.bodies, isEmpty);
    // The hash the server checks is the one of exactly these bytes.
    expect(sha256.convert(source.byteBodies.single).toString(), hasLength(64));
  });

  test('no integrity token means no header', () async {
    PlayIntegrityService.instance = _NoToken();
    final client = RecordingHttpClient({
      'POST /v1/social/media': FakeAnswer.json({'id': 'm'}),
    });
    final api = await apiWith(client);
    await api.uploadMedia(Uint8List.fromList([1]));
    expect(
      client
          .requestsTo('/v1/social/media')
          .single
          .headers
          .containsKey(integrityHeader),
      isFalse,
    );
  });

  test('myPosts and deletePost read the own-post shapes', () async {
    final client = RecordingHttpClient({
      'GET /v1/social/posts/mine': FakeAnswer.json({
        'posts': [
          {
            'id': 'abcdefghijkl',
            'status': 'rejected',
            'scan': 'clear',
            'title': 'Dal',
            'created_at': '2026-12-22T10:00:00Z',
            'published_at': null,
            'statement': {
              'restriction': 'removal',
              'ground': 'not_food',
              'clause': 'Rule 2',
              'facts': 'No food.',
              'redress_until': '2027-06-22T10:00:00Z',
              'sent_at': '2026-12-22T11:00:00Z',
              'seen_at': null,
            },
          },
          {'id': 'zzzzzzzzzzzz', 'status': 'in_review', 'scan': 'queued'},
        ],
      }),
      'DELETE /v1/social/posts/abcdefghijkl': FakeAnswer.json({
        'id': 'abcdefghijkl',
        'status': 'withdrawn',
      }),
    });
    final api = await apiWith(client);
    final posts = await api.myPosts();
    expect(posts, hasLength(2));
    expect(posts.first.statement?.ground, 'not_food');
    expect(posts.first.statement?.redressUntil, isNotNull);
    expect(posts.last.statement, isNull);
    await api.deletePost('abcdefghijkl');
    expect(client.sent.last.method, 'DELETE');
  });

  test(
    'backend error codes surface as ShowcaseException with that code',
    () async {
      final cases = <String, int>{
        'platepal_showcase_paused': 403,
        'platepal_profile_required': 403,
        'platepal_image_too_large': 413,
        'platepal_bad_image': 400,
        'platepal_showcase_rate_limit': 429,
        'platepal_post_limit': 429,
        'platepal_post_exists': 409,
      };
      for (final entry in cases.entries) {
        final client = RecordingHttpClient({
          'POST /v1/social/posts': FakeAnswer.json({
            'error': {'code': entry.key, 'message': 'No.'},
          }, status: entry.value),
        });
        final api = await apiWith(client);
        await expectLater(
          api.submitPost(
            payload: const {},
            mediaId: 'm',
            includeNutrition: true,
            rightsConfirmed: true,
          ),
          throwsA(
            isA<ShowcaseException>()
                .having((e) => e.code, 'code', entry.key)
                .having((e) => e.status, 'status', entry.value),
          ),
        );
      }
    },
  );

  test('a 413 without a JSON body (the proxy) is an oversize photo', () async {
    final client = RecordingHttpClient({
      'POST /v1/social/media': const FakeAnswer(413, '<html>too big</html>'),
    });
    final api = await apiWith(client);
    await expectLater(
      api.uploadMedia(Uint8List.fromList([1])),
      throwsA(
        isA<ShowcaseException>().having(
          (e) => e.code,
          'code',
          'platepal_image_too_large',
        ),
      ),
    );
  });

  test('an unreadable answer is platepal_bad_response', () async {
    final client = RecordingHttpClient({
      'GET /v1/social/me': const FakeAnswer(200, 'nope'),
    });
    final api = await apiWith(client);
    await expectLater(
      api.me(),
      throwsA(
        isA<ShowcaseException>().having(
          (e) => e.code,
          'code',
          'platepal_bad_response',
        ),
      ),
    );
  });
}

class _NoToken implements IntegrityTokenSource {
  @override
  Future<String?> tokenFor(String requestBody) async => null;

  @override
  Future<String?> tokenForBytes(List<int> requestBody) async => null;
}
