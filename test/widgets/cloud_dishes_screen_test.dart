import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/screens/settings/cloud_dishes_screen.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:platepal_tracker/l10n/localizations.dart';

Dish _dish(String id, String name) => Dish(
  id: id,
  name: name,
  ingredients: const [],
  nutrition: const NutritionInfo(calories: 200, protein: 4, carbs: 40, fat: 3),
  createdAt: DateTime.utc(2026, 12, 16),
  updatedAt: DateTime.utc(2026, 12, 16),
);

class _FakeDishService extends DishService {
  _FakeDishService(this.dishes);

  List<Dish> dishes;

  @override
  Future<List<Dish>> getAllDishes() async => List.unmodifiable(dishes);

  @override
  Future<Dish> saveDish(Dish dish) async {
    dishes = [...dishes.where((d) => d.id != dish.id), dish];
    return dish;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'one toggle syncs all local dishes and turning it off removes them',
    (tester) async {
      const token = 'pptr_dddddddddddddddddddddddddddddddd';
      await SecureKeyStore.writeAccountToken(token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('platepal_account_email', 'alice@example.com');

      final own = <String, Map<String, dynamic>>{};
      final requests = <http.Request>[];
      final service = PlatePalAccountService(
        httpClient: MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/auth/me')) {
            return http.Response(
              jsonEncode({
                'account': {'email': 'alice@example.com', 'plan': 'free'},
                'usage': {
                  'month': '2026-12',
                  'limit_usd': 2.0,
                  'used_usd': 0.0,
                  'remaining_usd': 2.0,
                  'request_count': 0,
                  'resets_at': '2027-01-01T00:00:00Z',
                  'default_model': 'google/gemini-3.5-flash-lite',
                  'service_available': true,
                },
              }),
              200,
            );
          }
          if (request.method == 'GET' && request.url.path.endsWith('/dishes')) {
            return http.Response(
              jsonEncode({
                'account': {'email': 'alice@example.com', 'plan': 'free'},
                'dishes': own.values.toList(),
                'shared_with_me': [],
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
              'shared_with': body['shared_with'] ?? [],
            };
            return http.Response(jsonEncode(own[id]), 200);
          }
          if (match != null && request.method == 'DELETE') {
            own.remove(Uri.decodeComponent(match.group(1)!));
            return http.Response(jsonEncode({'ok': true}), 200);
          }
          return http.Response('{}', 404);
        }),
      );
      final dishService = _FakeDishService([
        _dish('d1', 'Apple bowl'),
        _dish('d2', 'Pasta'),
      ]);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CloudDishesScreen(
            accountService: service,
            dishService: dishService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sync all dishes online'), findsOneWidget);
      expect(find.byType(SwitchListTile), findsOneWidget);
      expect(find.text('On this device only'), findsNWidgets(2));

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();

      expect(own.keys, containsAll(['d1', 'd2']));
      expect(find.text('Synced online: 2'), findsOneWidget);
      expect(await service.isCloudSyncEnabled('alice@example.com'), isTrue);

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      expect(find.text('Turn off online sync?'), findsOneWidget);
      await tester.tap(find.text('Turn off & remove'));
      await tester.pumpAndSettle();

      expect(own, isEmpty);
      expect(await service.isCloudSyncEnabled('alice@example.com'), isFalse);
      expect(requests.where((r) => r.method == 'DELETE').length, 2);
    },
  );
}
