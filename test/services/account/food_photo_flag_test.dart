import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platepal_tracker/services/account/platepal_account_service.dart';
import 'package:platepal_tracker/services/chat/food_photo_settings.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _token = 'pptr_aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

Map<String, dynamic> _usage() => {
  'month': '2026-12',
  'limit_usd': 2.0,
  'used_usd': 0.1,
  'remaining_usd': 1.9,
  'request_count': 1,
  'resets_at': '2027-01-01T00:00:00Z',
  'default_model': 'm',
  'service_available': true,
};

/// A fake account service whose `food_photo` answer can change.
class _Server {
  Object? foodPhoto = true;
  int status = 200;

  Map<String, dynamic> get account => {
    'email': 'a@example.com',
    'plan': 'free',
    if (foodPhoto != null) 'food_photo': foodPhoto,
  };

  late final client = MockClient((request) async {
    final path = request.url.path;
    if (path.endsWith('/auth/me')) {
      if (status != 200) return http.Response('{}', status);
      return http.Response(
        jsonEncode({'account': account, 'usage': _usage()}),
        200,
      );
    }
    if (path.endsWith('/auth/login') || path.endsWith('/auth/register')) {
      return http.Response(
        jsonEncode({'token': _token, 'account': account, 'usage': _usage()}),
        200,
      );
    }
    return http.Response(jsonEncode({'ok': true}), 200);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Server server;
  late PlatePalAccountService service;

  setUp(() {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    server = _Server();
    service = PlatePalAccountService(httpClient: server.client);
  });

  test('nothing stored means no access and the switch is on', () async {
    const settings = FoodPhotoSettings();
    expect(await settings.allowed(), isFalse);
    expect(await settings.enabled(), isTrue);
    expect(await settings.active(), isFalse);
  });

  test('login stores the flag, and a missing flag is false', () async {
    await service.login('a@example.com', 'password123');
    expect(await const FoodPhotoSettings().allowed(), isTrue);

    server.foodPhoto = null;
    await service.login('a@example.com', 'password123');
    expect(await const FoodPhotoSettings().allowed(), isFalse);
  });

  test('register stores the flag', () async {
    await service.register('a@example.com', 'password123');
    expect(await const FoodPhotoSettings().allowed(), isTrue);
  });

  test(
    'an account that is already signed in gets the flag from the refresh',
    () async {
      server.foodPhoto = false;
      await service.login('a@example.com', 'password123');
      expect(await const FoodPhotoSettings().allowed(), isFalse);

      server.foodPhoto = true;
      final state = await service.fetchAccount();
      expect(state?.session.foodPhoto, isTrue);
      expect(await const FoodPhotoSettings().allowed(), isTrue);

      server.foodPhoto = null;
      await service.fetchAccount();
      expect(await const FoodPhotoSettings().allowed(), isFalse);
    },
  );

  test('only a real true counts', () async {
    server.foodPhoto = 'yes';
    await service.login('a@example.com', 'password123');
    expect(await const FoodPhotoSettings().allowed(), isFalse);
  });

  test('a failed refresh keeps what was stored', () async {
    await service.login('a@example.com', 'password123');
    server.status = 500;
    await expectLater(service.fetchAccount(), throwsA(anything));
    expect(await const FoodPhotoSettings().allowed(), isTrue);
  });

  test('an expired session, logout and deletion forget flag and switch', () async {
    Future<void> signInWithFlagAndSwitchOff() async {
      server.status = 200;
      await service.login('a@example.com', 'password123');
      await const FoodPhotoSettings().setEnabled(false);
      expect(await const FoodPhotoSettings().allowed(), isTrue);
    }

    Future<void> expectForgotten() async {
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(FoodPhotoSettings.allowedKey), isFalse);
      expect(prefs.containsKey(FoodPhotoSettings.enabledKey), isFalse);
      expect(await const FoodPhotoSettings().active(), isFalse);
    }

    await signInWithFlagAndSwitchOff();
    server.status = 401;
    expect(await service.fetchAccount(), isNull);
    await expectForgotten();

    await signInWithFlagAndSwitchOff();
    await service.logout();
    await expectForgotten();

    await signInWithFlagAndSwitchOff();
    await service.deleteAccount('password123');
    await expectForgotten();
  });

  test('the switch is on by default and keeps its value', () async {
    const settings = FoodPhotoSettings();
    await settings.rememberAllowed(true);
    expect(await settings.active(), isTrue);
    await settings.setEnabled(false);
    expect(await settings.active(), isFalse);
    expect(await settings.allowed(), isTrue);
    await settings.setEnabled(true);
    expect(await settings.active(), isTrue);
  });

  test('a damaged stored value counts as missing', () async {
    SharedPreferences.setMockInitialValues({
      FoodPhotoSettings.allowedKey: 'true',
      FoodPhotoSettings.enabledKey: 3,
    });
    const settings = FoodPhotoSettings();
    expect(await settings.allowed(), isFalse);
    expect(await settings.enabled(), isTrue);
  });
}
