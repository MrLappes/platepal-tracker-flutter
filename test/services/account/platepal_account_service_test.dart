import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/community/community_settings.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _usage() => {
  'month': '2026-12',
  'limit_usd': 2.0,
  'used_usd': 0.1,
  'remaining_usd': 1.9,
  'request_count': 1,
  'resets_at': '2027-01-01T00:00:00Z',
  'default_model': 'google/gemini-3.5-flash-lite',
  'service_available': true,
};

Dish _dish(String id) => Dish(
  id: id,
  name: 'Apple bowl',
  ingredients: const [],
  nutrition: const NutritionInfo(calories: 200, protein: 4, carbs: 40, fat: 3),
  createdAt: DateTime.utc(2026, 12, 16),
  updatedAt: DateTime.utc(2026, 12, 16),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'register stores the session and fetchAccount uses its bearer token',
    () async {
      const token = 'pptr_aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
      final requests = <http.Request>[];
      final service = PlatePalAccountService(
        httpClient: MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/auth/register')) {
            return http.Response(
              jsonEncode({
                'token': token,
                'account': {'email': 'alice@example.com', 'plan': 'free'},
                'usage': _usage(),
              }),
              200,
            );
          }
          if (request.url.path.endsWith('/auth/me')) {
            return http.Response(
              jsonEncode({
                'account': {'email': 'alice@example.com', 'plan': 'free'},
                'usage': _usage(),
              }),
              200,
            );
          }
          if (request.url.path.endsWith('/auth/logout')) {
            return http.Response(jsonEncode({'ok': true}), 200);
          }
          return http.Response('{}', 404);
        }),
      );

      final state = await service.register('Alice@Example.com', 'password123');
      expect(state.session.email, 'alice@example.com');
      expect(state.session.plan, 'free');
      expect(await SecureKeyStore.readAccountToken(), token);
      expect(await service.storedEmail(), 'alice@example.com');
      final body = jsonDecode(requests.first.body) as Map<String, dynamic>;
      expect(body['email'], 'Alice@Example.com');
      expect(body['password'], 'password123');
      expect(body.containsKey('api_key'), isFalse);

      final fetched = await service.fetchAccount();
      expect(fetched?.session.email, 'alice@example.com');
      expect(requests[1].headers['Authorization'], 'Bearer $token');

      await service.logout();
      expect(await SecureKeyStore.readAccountToken(), isNull);
      expect(await service.storedEmail(), isNull);
      expect(requests.last.url.path, endsWith('/auth/logout'));
    },
  );

  test('logout forgets what the server said about the preview', () async {
    SharedPreferences.setMockInitialValues({
      CommunitySettings.showcasePreviewKey: true,
      CommunitySettings.canViewShowcaseKey: false,
      'platepal_account_email': 'alice@example.com',
    });
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({
      'platepal_account_token': 'tok',
    });
    final service = PlatePalAccountService(
      httpClient: MockClient((_) async => http.Response('{}', 200)),
    );
    await service.logout();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(CommunitySettings.showcasePreviewKey), isFalse);
    expect(prefs.containsKey(CommunitySettings.canViewShowcaseKey), isFalse);
  });

  test('login rejects wrong credentials with the server code', () async {
    final service = PlatePalAccountService(
      httpClient: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {
              'message': 'Wrong email or password.',
              'code': 'platepal_invalid_credentials',
            },
          }),
          401,
        ),
      ),
    );
    await expectLater(
      service.login('alice@example.com', 'wrongpassword'),
      throwsA(
        isA<PlatePalAccountException>()
            .having((e) => e.code, 'code', 'platepal_invalid_credentials')
            .having((e) => e.isUnauthorized, 'isUnauthorized', isTrue),
      ),
    );
  });

  test(
    'cloud dish save, list, share and delete go through the account API',
    () async {
      const token = 'pptr_bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';
      await SecureKeyStore.writeAccountToken(token);
      final requests = <http.Request>[];
      final dishJson = _dish('dish-1').toJson();
      final service = PlatePalAccountService(
        httpClient: MockClient((request) async {
          requests.add(request);
          if (request.method == 'PUT' &&
              request.url.path.endsWith('/dishes/dish-1')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['dish']['id'], 'dish-1');
            expect(body.containsKey('api_key'), isFalse);
            return http.Response(
              jsonEncode({
                'id': 'dish-1',
                'dish': dishJson,
                'updated_at': '2026-12-16T00:00:00Z',
                'shared_with': body['shared_with'] ?? [],
              }),
              200,
            );
          }
          if (request.method == 'GET' && request.url.path.endsWith('/dishes')) {
            return http.Response(
              jsonEncode({
                'account': {'email': 'alice@example.com', 'plan': 'free'},
                'dishes': [
                  {
                    'id': 'dish-1',
                    'dish': dishJson,
                    'updated_at': '2026-12-16T00:00:00Z',
                    'shared_with': ['bob@example.com'],
                    'owner_email': null,
                  },
                ],
                'shared_with_me': [
                  {
                    'id': 'dish-2',
                    'dish':
                        _dish('dish-2').copyWith(name: 'Shared soup').toJson(),
                    'updated_at': '2026-12-16T00:00:00Z',
                    'shared_with': [],
                    'owner_email': 'bob@example.com',
                    'shared_with_me': true,
                  },
                ],
              }),
              200,
            );
          }
          if (request.url.path.endsWith('/dishes/dish-1/share')) {
            return http.Response(
              jsonEncode({
                'id': 'dish-1',
                'shared_with': ['bob@example.com'],
              }),
              200,
            );
          }
          if (request.url.path.endsWith('/dishes/dish-1') &&
              request.method == 'DELETE') {
            return http.Response(jsonEncode({'ok': true}), 200);
          }
          return http.Response('{}', 404);
        }),
      );

      final saved = await service.saveCloudDish(
        _dish('dish-1'),
        sharedWith: ['bob@example.com'],
      );
      expect(saved.id, 'dish-1');
      expect(saved.sharedWith, ['bob@example.com']);

      final collection = await service.listCloudDishes();
      expect(collection.own.single.sharedWith, ['bob@example.com']);
      expect(collection.sharedWithMe.single.ownerEmail, 'bob@example.com');
      expect(collection.sharedWithMe.single.dish.name, 'Shared soup');

      final shares = await service.shareCloudDish('dish-1', 'bob@example.com');
      expect(shares, ['bob@example.com']);
      await service.deleteCloudDish('dish-1');
      expect(
        requests.every((r) => r.headers['Authorization'] == 'Bearer $token'),
        isTrue,
      );
    },
  );

  test(
    'sync all dishes uploads every local dish, keeps shares and deletes stale online copies',
    () async {
      const token = 'pptr_cccccccccccccccccccccccccccccccc';
      await SecureKeyStore.writeAccountToken(token);
      final requests = <http.Request>[];
      final own = <String, Map<String, dynamic>>{
        'dish-1': {
          'id': 'dish-1',
          'dish': _dish('dish-1').toJson(),
          'updated_at': '2026-12-16T00:00:00Z',
          'shared_with': ['bob@example.com'],
        },
        'stale': {
          'id': 'stale',
          'dish': _dish('stale').toJson(),
          'updated_at': '2026-12-16T00:00:00Z',
          'shared_with': ['bob@example.com'],
        },
      };
      final sharedWithMe = {
        'id': 'shared-1',
        'dish': _dish('shared-1').toJson(),
        'updated_at': '2026-12-16T00:00:00Z',
        'shared_with': [],
        'owner_email': 'bob@example.com',
        'shared_with_me': true,
      };
      final service = PlatePalAccountService(
        httpClient: MockClient((request) async {
          requests.add(request);
          if (request.method == 'GET' && request.url.path.endsWith('/dishes')) {
            return http.Response(
              jsonEncode({
                'account': {'email': 'alice@example.com', 'plan': 'free'},
                'dishes': own.values.toList(),
                'shared_with_me': [sharedWithMe],
              }),
              200,
            );
          }
          final match = RegExp(
            r'/dishes/([^/]+)$',
          ).firstMatch(request.url.path);
          if (match != null && request.method == 'PUT') {
            final id = Uri.decodeComponent(match.group(1)!);
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            own[id] = {
              'id': id,
              'dish': body['dish'],
              'updated_at': '2026-12-18T00:00:00Z',
              'shared_with':
                  body['shared_with'] ?? own[id]?['shared_with'] ?? [],
            };
            return http.Response(jsonEncode(own[id]), 200);
          }
          if (match != null && request.method == 'DELETE') {
            final id = Uri.decodeComponent(match.group(1)!);
            own.remove(id);
            return http.Response(jsonEncode({'ok': true}), 200);
          }
          return http.Response('{}', 404);
        }),
      );

      final updatedDish1 = _dish('dish-1').copyWith(name: 'Updated bowl');
      final newDish = _dish('dish-3');
      final collection = await service.syncAllDishes([updatedDish1, newDish]);

      expect(
        collection.own.map((d) => d.id),
        containsAll(['dish-1', 'dish-3']),
      );
      expect(collection.own.any((d) => d.id == 'stale'), isFalse);
      expect(collection.sharedWithMe.single.id, 'shared-1');
      final put1 = requests.firstWhere(
        (r) => r.method == 'PUT' && r.url.path.endsWith('/dishes/dish-1'),
      );
      expect((jsonDecode(put1.body) as Map<String, dynamic>)['shared_with'], [
        'bob@example.com',
      ]);
      final deleteStale = requests.firstWhere(
        (r) => r.method == 'DELETE' && r.url.path.endsWith('/dishes/stale'),
      );
      expect(deleteStale.method, 'DELETE');

      await service.clearCloudDishes();
      expect(own, isEmpty);

      expect(await service.isCloudSyncEnabled('Alice@Example.com'), isFalse);
      await service.setCloudSyncEnabled('alice@example.com', true);
      expect(await service.isCloudSyncEnabled('alice@example.com'), isTrue);
      expect(await service.isCloudSyncEnabled('other@example.com'), isFalse);
    },
  );

  test('change password, reset password and account deletion', () async {
    const oldToken = 'pptr_ffffffffffffffffffffffffffffffff';
    const newToken = 'pptr_11111111111111111111111111111111';
    await SecureKeyStore.writeAccountToken(oldToken);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('platepal_account_email', 'alice@example.com');
    await prefs.setBool('platepal_cloud_sync_all:alice@example.com', true);
    final requests = <http.Request>[];
    final service = PlatePalAccountService(
      httpClient: MockClient((request) async {
        requests.add(request);
        if (request.url.path.endsWith('/auth/password')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['current_password'], 'password123');
          expect(body['new_password'], 'newpassword456');
          expect(request.headers['Authorization'], 'Bearer $oldToken');
          return http.Response(
            jsonEncode({
              'token': newToken,
              'account': {'email': 'alice@example.com', 'plan': 'free'},
              'usage': _usage(),
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/auth/password/forgot')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['email'], 'alice@example.com');
          return http.Response(jsonEncode({'ok': true}), 200);
        }
        if (request.url.path.endsWith('/auth/password/reset')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['code'], 'resetcode');
          expect(body['new_password'], 'newpassword456');
          return http.Response(jsonEncode({'ok': true}), 200);
        }
        if (request.url.path.endsWith('/auth/delete')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['password'], 'newpassword456');
          expect(request.headers['Authorization'], 'Bearer $newToken');
          return http.Response(jsonEncode({'ok': true}), 200);
        }
        return http.Response('{}', 404);
      }),
    );

    final changed = await service.changePassword(
      'password123',
      'newpassword456',
    );
    expect(changed.token, newToken);
    expect(await SecureKeyStore.readAccountToken(), newToken);

    await service.requestPasswordReset('alice@example.com');
    await service.resetPassword(
      'alice@example.com',
      'resetcode',
      'newpassword456',
    );
    await service.deleteAccount('newpassword456');
    expect(await SecureKeyStore.readAccountToken(), isNull);
    expect(await service.storedEmail(), isNull);
    expect(await service.isCloudSyncEnabled('alice@example.com'), isFalse);
    expect(requests.length, 4);
  });

  test(
    'sessionToken is null when signed out and the stored token otherwise',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      final service = PlatePalAccountService();
      expect(await service.sessionToken(), isNull);
      await SecureKeyStore.writeAccountToken('ppt_abc');
      expect(await service.sessionToken(), 'ppt_abc');
      await SecureKeyStore.deleteAccountToken();
      expect(await service.sessionToken(), isNull);
    },
  );
}
