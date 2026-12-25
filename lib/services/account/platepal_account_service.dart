import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/dish.dart';
import '../chat/food_photo_settings.dart';
import '../chat/openai_service.dart' show ManagedUsage, OpenAIService;
import '../integrity/play_integrity_service.dart';
import '../secure_key_store.dart';

/// Whether this account is connected with a PlatePal account (optional,
/// voluntary; the server stores only the pairing and its time).
class PlatePalLinkStatus {
  const PlatePalLinkStatus({
    required this.available,
    required this.linked,
    this.since,
    this.pending = false,
  });

  final bool available;
  final bool linked;
  final DateTime? since;
  final bool pending;
}

/// A plate sent from PlatePal (name, description, ingredient names, date).
class PlatePalInboxItem {
  const PlatePalInboxItem({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.role,
    this.description,
    this.plateDate,
    this.receivedAt,
  });

  final String id;
  final String name;
  final String? description;
  final List<String> ingredients;

  /// `hosted` or `joined`.
  final String role;
  final String? plateDate;
  final DateTime? receivedAt;

  static PlatePalInboxItem? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['id'];
    final name = json['name'];
    final ingredients = json['ingredients'];
    if (id is! String || name is! String || ingredients is! List) return null;
    return PlatePalInboxItem(
      id: id,
      name: name,
      description: json['description'] as String?,
      ingredients: ingredients.whereType<String>().toList(),
      role: json['role'] == 'hosted' ? 'hosted' : 'joined',
      plateDate: json['plate_date'] as String?,
      receivedAt: DateTime.tryParse('${json['received_at']}'),
    );
  }
}

/// A started link: the id PlatePal confirms and the PKCE verifier that stays
/// on this device.
class PlatePalLinkAttempt {
  const PlatePalLinkAttempt({required this.linkId, required this.verifier});

  final String linkId;
  final String verifier;

  Uri get platePalUri => Uri(
    scheme: 'platepal',
    host: 'link',
    queryParameters: {'lid': linkId, 'c': pkceChallenge(verifier)},
  );
}

/// base64url (no padding) of the SHA-256 of [verifier].
String pkceChallenge(String verifier) => base64Url
    .encode(sha256.convert(utf8.encode(verifier)).bytes)
    .replaceAll('=', '');

String newPkceVerifier([Random? random]) {
  final rng = random ?? Random.secure();
  return base64Url
      .encode([for (var i = 0; i < 32; i++) rng.nextInt(256)])
      .replaceAll('=', '');
}

class PlatePalAccountException implements Exception {
  const PlatePalAccountException(this.message, {this.code, this.statusCode});

  final String message;
  final String? code;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

class AccountSession {
  const AccountSession({
    required this.email,
    required this.plan,
    this.createdAt,
    this.emailVerified,
    this.foodPhoto = false,
  });

  final String email;
  final String plan;
  final String? createdAt;

  /// Whether the account email is confirmed; null when the backend does not
  /// report it (older servers), which is treated as verified.
  final bool? emailVerified;

  /// The account may use the food photo model trial; missing means no.
  final bool foodPhoto;

  bool get needsEmailVerification => emailVerified == false;

  factory AccountSession.fromJson(
    Map<String, dynamic> json, {
    bool? fallbackEmailVerified,
  }) {
    final verified = json['email_verified'];
    return AccountSession(
      foodPhoto: json['food_photo'] == true,
      email: '${json['email'] ?? ''}',
      plan: '${json['plan'] ?? 'free'}',
      createdAt: json['created_at']?.toString(),
      emailVerified: verified is bool ? verified : fallbackEmailVerified,
    );
  }
}

class AccountState {
  const AccountState({required this.session, required this.usage, this.token});

  final AccountSession session;
  final ManagedUsage usage;
  final String? token;
}

class CloudDish {
  const CloudDish({
    required this.id,
    required this.dish,
    required this.updatedAt,
    required this.sharedWith,
    this.ownerEmail,
    this.sharedWithMe = false,
  });

  final String id;
  final Dish dish;
  final String updatedAt;
  final List<String> sharedWith;
  final String? ownerEmail;
  final bool sharedWithMe;
}

class CloudDishCollection {
  const CloudDishCollection({required this.own, required this.sharedWithMe});

  final List<CloudDish> own;
  final List<CloudDish> sharedWithMe;
}

/// Account, managed AI quota and optional online-dish API for PlatePal Tracker.
///
/// BYOK API keys never pass through this service: they stay in the platform
/// secure storage and are sent only to the provider the user configured.
class PlatePalAccountService {
  PlatePalAccountService({http.Client? httpClient}) : _httpClient = httpClient;

  static const String baseUrl = OpenAIService.managedBaseUrl;
  static const String _emailKey = 'platepal_account_email';
  static const String _cloudSyncKeyPrefix = 'platepal_cloud_sync_all:';
  static const Duration _timeout = Duration(seconds: 30);

  final http.Client? _httpClient;

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final encoded = body == null ? null : jsonEncode(body);
    return _dispatch(method, uri, headers, encoded, path);
  }

  static const Set<String> _integrityPaths = {'/auth/register', '/auth/login'};

  Future<http.Response> _dispatch(
    String method,
    Uri uri,
    Map<String, String> baseHeaders,
    String? encoded,
    String path,
  ) async {
    var headers = baseHeaders;
    if (encoded != null && _integrityPaths.contains(path)) {
      final integrity = await PlayIntegrityService.instance.tokenFor(encoded);
      if (integrity != null) headers = {...headers, integrityHeader: integrity};
    }
    final client = _httpClient;
    late final Future<http.Response> future;
    switch (method) {
      case 'GET':
        future =
            client != null
                ? client.get(uri, headers: headers)
                : http.get(uri, headers: headers);
      case 'POST':
        future =
            client != null
                ? client.post(uri, headers: headers, body: encoded)
                : http.post(uri, headers: headers, body: encoded);
      case 'PUT':
        future =
            client != null
                ? client.put(uri, headers: headers, body: encoded)
                : http.put(uri, headers: headers, body: encoded);
      case 'DELETE':
        future =
            client != null
                ? client.delete(uri, headers: headers)
                : http.delete(uri, headers: headers);
      default:
        throw ArgumentError.value(method, 'method');
    }
    return future.timeout(
      _timeout,
      onTimeout:
          () =>
              throw const PlatePalAccountException(
                'The PlatePal service took too long to answer. Check your connection.',
                code: 'platepal_timeout',
              ),
    );
  }

  Never _throwHttp(http.Response response) {
    String message = 'The PlatePal service returned an error.';
    String? code;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        if (error is Map<String, dynamic>) {
          message = '${error['message'] ?? message}';
          code = error['code']?.toString();
        }
      }
    } catch (_) {}
    throw PlatePalAccountException(
      message,
      code: code,
      statusCode: response.statusCode,
    );
  }

  Map<String, dynamic> _decodeObject(http.Response response, String path) {
    if (response.statusCode != 200) _throwHttp(response);
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    throw PlatePalAccountException(
      'Unexpected response from $path.',
      code: 'platepal_bad_response',
      statusCode: response.statusCode,
    );
  }

  Future<String> _token() async {
    final token = await SecureKeyStore.readAccountToken();
    if (token == null || token.isEmpty) {
      throw const PlatePalAccountException(
        'Sign in to your PlatePal account first.',
        code: 'platepal_login_required',
        statusCode: 401,
      );
    }
    return token;
  }

  /// The signed-in account's bearer token, or null when signed out. Community
  /// calls use it to act as the account (reports, profile, own posts).
  Future<String?> sessionToken() async {
    final token = await SecureKeyStore.readAccountToken();
    return token == null || token.isEmpty ? null : token;
  }

  Future<void> _storeSession(String token, String email) async {
    await SecureKeyStore.writeAccountToken(token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, email);
  }

  Future<String?> storedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  // -- PlatePal link and inbox ---------------------------------------------

  Future<PlatePalLinkStatus> linkStatus() async {
    final data = _decodeObject(
      await _send('GET', '/link', token: await _token()),
      '/link',
    );
    return PlatePalLinkStatus(
      available: data['available'] == true,
      linked: data['linked'] == true,
      since: DateTime.tryParse('${data['since']}'),
      pending: data['pending'] == true,
    );
  }

  /// Starts a connection; open [PlatePalLinkAttempt.platePalUri] next.
  Future<PlatePalLinkAttempt> linkStart() async {
    final verifier = newPkceVerifier();
    final data = _decodeObject(
      await _send(
        'POST',
        '/link/start',
        token: await _token(),
        body: {'challenge': pkceChallenge(verifier)},
      ),
      '/link/start',
    );
    final id = data['link_id'];
    if (id is! String) {
      throw const PlatePalAccountException(
        'The PlatePal service returned an incomplete response.',
        code: 'platepal_bad_response',
      );
    }
    return PlatePalLinkAttempt(linkId: id, verifier: verifier);
  }

  /// Activates the link once PlatePal confirmed. Throws a
  /// `platepal_link_pending` exception while PlatePal has not confirmed yet.
  Future<DateTime?> linkConfirm(PlatePalLinkAttempt attempt) async {
    final data = _decodeObject(
      await _send(
        'POST',
        '/link/confirm',
        token: await _token(),
        body: {'link_id': attempt.linkId, 'verifier': attempt.verifier},
      ),
      '/link/confirm',
    );
    return DateTime.tryParse('${data['since']}');
  }

  Future<void> linkDisconnect() async {
    _decodeObject(
      await _send('DELETE', '/link', token: await _token()),
      '/link',
    );
  }

  Future<List<PlatePalInboxItem>> inboxList() async {
    final data = _decodeObject(
      await _send('GET', '/inbox', token: await _token()),
      '/inbox',
    );
    final items = data['items'];
    if (items is! List) return const [];
    return items.map(PlatePalInboxItem.fromJson).nonNulls.toList();
  }

  Future<void> inboxDelete(String id) async {
    _decodeObject(
      await _send(
        'DELETE',
        '/inbox/${Uri.encodeComponent(id)}',
        token: await _token(),
      ),
      '/inbox',
    );
  }

  AccountState _parseAuth(Map<String, dynamic> data) {
    final token = data['token'];
    final account = data['account'];
    final usage = data['usage'];
    if (token is! String || token.isEmpty || account is! Map<String, dynamic>) {
      throw const PlatePalAccountException(
        'The PlatePal service returned an incomplete response.',
        code: 'platepal_bad_response',
      );
    }
    final topLevelVerified = data['email_verified'];
    final session = AccountSession.fromJson(
      account,
      fallbackEmailVerified: topLevelVerified is bool ? topLevelVerified : null,
    );
    final parsedUsage =
        usage is Map<String, dynamic>
            ? ManagedUsage.fromJson(usage)
            : const ManagedUsage(
              month: '',
              limitUsd: 2.0,
              usedUsd: 0.0,
              remainingUsd: 2.0,
              requestCount: 0,
              resetsAt: null,
              defaultModel: '',
              serviceAvailable: false,
            );
    return AccountState(session: session, usage: parsedUsage, token: token);
  }

  /// Creates an account. [acceptedTermsVersion] and [ageConfirmed] record the
  /// terms and "16 or older / parental consent" confirmation the user gave.
  Future<AccountState> register(
    String email,
    String password, {
    String? acceptedTermsVersion,
    bool? ageConfirmed,
  }) async {
    final data = _decodeObject(
      await _send(
        'POST',
        '/auth/register',
        body: {
          'email': email.trim(),
          'password': password,
          if (acceptedTermsVersion != null)
            'accepted_terms_version': acceptedTermsVersion,
          if (ageConfirmed != null) 'age_confirmed': ageConfirmed,
        },
      ),
      '/auth/register',
    );
    final state = _parseAuth(data);
    await _storeSession(state.token!, state.session.email);
    await const FoodPhotoSettings().rememberAllowed(state.session.foodPhoto);
    return state;
  }

  Future<AccountState> login(String email, String password) async {
    final data = _decodeObject(
      await _send(
        'POST',
        '/auth/login',
        body: {'email': email.trim(), 'password': password},
      ),
      '/auth/login',
    );
    final state = _parseAuth(data);
    await _storeSession(state.token!, state.session.email);
    await const FoodPhotoSettings().rememberAllowed(state.session.foodPhoto);
    return state;
  }

  Future<AccountState> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final token = await _token();
    final data = _decodeObject(
      await _send(
        'POST',
        '/auth/password',
        token: token,
        body: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      ),
      '/auth/password',
    );
    final state = _parseAuth(data);
    await _storeSession(state.token!, state.session.email);
    return state;
  }

  Future<void> requestPasswordReset(String email) async {
    _decodeObject(
      await _send(
        'POST',
        '/auth/password/forgot',
        body: {'email': email.trim()},
      ),
      '/auth/password/forgot',
    );
  }

  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    _decodeObject(
      await _send(
        'POST',
        '/auth/password/reset',
        body: {
          'email': email.trim(),
          'code': code.trim(),
          'new_password': newPassword,
        },
      ),
      '/auth/password/reset',
    );
  }

  Future<void> deleteAccount(String password) async {
    final token = await _token();
    final email = await storedEmail();
    _decodeObject(
      await _send(
        'POST',
        '/auth/delete',
        token: token,
        body: {'password': password},
      ),
      '/auth/delete',
    );
    await SecureKeyStore.deleteAccountToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await _forgetAccountFlags(prefs);
    if (email != null) {
      await prefs.remove(_cloudSyncKey(email));
    }
    await OpenAIService().setIsManagedMode(false);
  }

  Future<AccountState?> fetchAccount() async {
    final token = await SecureKeyStore.readAccountToken();
    if (token == null || token.isEmpty) return null;
    final response = await _send('GET', '/auth/me', token: token);
    if (response.statusCode == 401) {
      await SecureKeyStore.deleteAccountToken();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_emailKey);
      await _forgetAccountFlags(prefs);
      return null;
    }
    final data = _decodeObject(response, '/auth/me');
    final account = data['account'];
    final usage = data['usage'];
    if (account is! Map<String, dynamic>) {
      throw const PlatePalAccountException(
        'The PlatePal service returned an incomplete response.',
        code: 'platepal_bad_response',
      );
    }
    final topLevelVerified = data['email_verified'];
    final session = AccountSession.fromJson(
      account,
      fallbackEmailVerified: topLevelVerified is bool ? topLevelVerified : null,
    );
    final parsedUsage =
        usage is Map<String, dynamic>
            ? ManagedUsage.fromJson(usage)
            : const ManagedUsage(
              month: '',
              limitUsd: 2.0,
              usedUsd: 0.0,
              remainingUsd: 2.0,
              requestCount: 0,
              resetsAt: null,
              defaultModel: '',
              serviceAvailable: false,
            );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, session.email);
    // Accounts that were already signed in get the flag from this refresh.
    await const FoodPhotoSettings().rememberAllowed(session.foodPhoto);
    return AccountState(session: session, usage: parsedUsage);
  }

  /// Reads what `/auth/me` says about this account's access to the food
  /// photo model, so that accounts that were signed in before it existed see
  /// the switch without a new login. Quiet: no token, no network, a failed
  /// answer (also 401) change nothing, and the session is left alone.
  Future<void> refreshFoodPhotoAccess() async {
    try {
      final token = await SecureKeyStore.readAccountToken();
      if (token == null || token.isEmpty) return;
      final response = await _send('GET', '/auth/me', token: token);
      if (response.statusCode != 200) return;
      final account = _decodeObject(response, '/auth/me')['account'];
      if (account is! Map<String, dynamic>) return;
      await const FoodPhotoSettings().rememberAllowed(
        account['food_photo'] == true,
      );
    } catch (_) {
      // Keeps what was stored.
    }
  }

  /// Asks the backend to send a new verification email (code and link).
  Future<void> requestEmailVerification() async {
    _decodeObject(
      await _send(
        'POST',
        '/auth/verify-email/request',
        token: await _token(),
        body: const {},
      ),
      '/auth/verify-email/request',
    );
  }

  /// Confirms the email with the 6-digit code from the verification mail.
  Future<void> verifyEmail(String code) async {
    _decodeObject(
      await _send(
        'POST',
        '/auth/verify-email',
        token: await _token(),
        body: {'code': code.trim()},
      ),
      '/auth/verify-email',
    );
  }

  /// Everything the server stores about this account (GDPR access/portability)
  /// as pretty-printed JSON text.
  Future<String> exportAccountData() async {
    final data = _decodeObject(
      await _send('GET', '/account/export', token: await _token()),
      '/account/export',
    );
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<void> logout() async {
    final token = await SecureKeyStore.readAccountToken();
    try {
      if (token != null && token.isNotEmpty) {
        await _send('POST', '/auth/logout', token: token);
      }
    } catch (_) {
      // Local sign-out still wins if the network is unavailable.
    }
    await SecureKeyStore.deleteAccountToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await _forgetAccountFlags(prefs);
    await OpenAIService().setIsManagedMode(false);
  }

  /// What the server said about the account (the showcase preview, the food
  /// photo model) belongs to the signed-in account; it must not outlive the
  /// session.
  Future<void> _forgetAccountFlags(SharedPreferences prefs) async {
    await FoodPhotoSettings.forget(prefs);
    // The keys of CommunitySettings, spelled out: the community code stays
    // out of this file (see community_silence_test).
    await prefs.remove('community_showcase_preview');
    await prefs.remove('community_can_view_showcase');
  }

  Future<ManagedUsage> refreshUsage() async {
    final data = _decodeObject(
      await _send('GET', '/usage', token: await _token()),
      '/usage',
    );
    return ManagedUsage.fromJson(data);
  }

  CloudDish _parseCloudDish(Map<String, dynamic> json) {
    final dishJson = json['dish'];
    if (dishJson is! Map<String, dynamic>) {
      throw const PlatePalAccountException(
        'The PlatePal service returned an invalid dish.',
        code: 'platepal_bad_response',
      );
    }
    final shared = json['shared_with'];
    return CloudDish(
      id: '${json['id'] ?? dishJson['id'] ?? ''}',
      dish: Dish.fromJson(dishJson),
      updatedAt: '${json['updated_at'] ?? ''}',
      sharedWith:
          shared is List
              ? shared.map((item) => '$item').toList(growable: false)
              : const [],
      ownerEmail: json['owner_email']?.toString(),
      sharedWithMe: json['shared_with_me'] == true,
    );
  }

  Future<CloudDishCollection> listCloudDishes() async {
    final token = await _token();
    final response = await _send('GET', '/dishes', token: token);
    if (response.statusCode == 401) {
      await SecureKeyStore.deleteAccountToken();
    }
    final data = _decodeObject(response, '/dishes');
    List<CloudDish> parseList(Object? value) {
      if (value is! List) return const [];
      return value
          .whereType<Map<String, dynamic>>()
          .map(_parseCloudDish)
          .toList(growable: false);
    }

    return CloudDishCollection(
      own: parseList(data['dishes']),
      sharedWithMe: parseList(data['shared_with_me']),
    );
  }

  Future<CloudDish> saveCloudDish(Dish dish, {List<String>? sharedWith}) async {
    final token = await _token();
    final response = await _send(
      'PUT',
      '/dishes/${Uri.encodeComponent(dish.id)}',
      token: token,
      body: {
        'dish': dish.toJson(),
        if (sharedWith != null) 'shared_with': sharedWith,
      },
    );
    return _parseCloudDish(_decodeObject(response, '/dishes/${dish.id}'));
  }

  Future<void> deleteCloudDish(String dishId) async {
    final token = await _token();
    final response = await _send(
      'DELETE',
      '/dishes/${Uri.encodeComponent(dishId)}',
      token: token,
    );
    _decodeObject(response, '/dishes/$dishId');
  }

  Future<List<String>> shareCloudDish(String dishId, String email) async {
    final token = await _token();
    final response = await _send(
      'POST',
      '/dishes/${Uri.encodeComponent(dishId)}/share',
      token: token,
      body: {'email': email.trim()},
    );
    final data = _decodeObject(response, '/dishes/$dishId/share');
    final shares = data['shared_with'];
    return shares is List
        ? shares.map((item) => '$item').toList(growable: false)
        : const [];
  }

  Future<List<String>> unshareCloudDish(String dishId, String email) async {
    final token = await _token();
    final response = await _send(
      'POST',
      '/dishes/${Uri.encodeComponent(dishId)}/unshare',
      token: token,
      body: {'email': email.trim()},
    );
    final data = _decodeObject(response, '/dishes/$dishId/unshare');
    final shares = data['shared_with'];
    return shares is List
        ? shares.map((item) => '$item').toList(growable: false)
        : const [];
  }

  String _cloudSyncKey(String email) =>
      '$_cloudSyncKeyPrefix${email.trim().toLowerCase()}';

  /// Whether all local dishes for this account should be mirrored online.
  Future<bool> isCloudSyncEnabled(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_cloudSyncKey(email)) ?? false;
  }

  Future<void> setCloudSyncEnabled(String email, bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_cloudSyncKey(email), enabled);
  }

  /// Mirrors all [localDishes] to the account: uploads/updates every local
  /// dish (keeping existing email shares) and removes own online dishes whose
  /// local copy no longer exists. Shared-with-me dishes are untouched.
  Future<CloudDishCollection> syncAllDishes(List<Dish> localDishes) async {
    final current = await listCloudDishes();
    final existingById = {for (final item in current.own) item.id: item};
    final localIds = localDishes.map((dish) => dish.id).toSet();

    for (final dish in localDishes) {
      await saveCloudDish(dish, sharedWith: existingById[dish.id]?.sharedWith);
    }
    for (final item in current.own) {
      if (!localIds.contains(item.id)) {
        await deleteCloudDish(item.id);
      }
    }
    return listCloudDishes();
  }

  /// Removes every dish this account has saved online (and therefore every
  /// share of those dishes). Local dishes and dishes shared with me stay.
  Future<void> clearCloudDishes() async {
    final current = await listCloudDishes();
    for (final item in current.own) {
      await deleteCloudDish(item.id);
    }
  }
}
