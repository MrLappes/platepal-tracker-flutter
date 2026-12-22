import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../models/showcase_post.dart';
import '../account/platepal_account_service.dart';
import '../integrity/play_integrity_service.dart';
import 'community_settings.dart';
import 'showcase_api.dart';

/// The signed-in author's side of the community: profile, photo upload, post
/// submission and own posts. Like [ShowcaseApi] it refuses every call while the
/// community is off, before a request is built. Every write carries a fresh
/// Play Integrity token bound to the exact request body (for the photo, the
/// raw bytes).
///
/// Failures are [ShowcaseException]s whose `code` is the server's error code,
/// for example `platepal_showcase_paused`, `platepal_profile_required`,
/// `platepal_image_too_large`, `platepal_bad_image`,
/// `platepal_showcase_rate_limit`, `platepal_post_limit` (429) and
/// `platepal_post_exists` (409, the dish has an open post).
class SocialApi {
  SocialApi({
    http.Client? httpClient,
    PlatePalAccountService? account,
    CommunitySettings? settings,
  }) : _httpClient = httpClient,
       _account = account ?? PlatePalAccountService(httpClient: httpClient),
       _settings = settings ?? const CommunitySettings();

  static const Duration _timeout = Duration(seconds: 30);
  static const Duration _uploadTimeout = Duration(seconds: 90);

  final http.Client? _httpClient;
  final PlatePalAccountService _account;
  final CommunitySettings _settings;

  Future<SocialMe> me() async {
    final response = await _send('GET', '/social/me');
    final me = _parse(response, SocialMe.fromJson);
    await _settings.rememberShowcasePreview(
      preview: me.showcasePreview,
      canView: me.canViewShowcase,
    );
    return me;
  }

  Future<SocialMe> saveProfile({
    required String handle,
    required String displayName,
    required String avatar,
    required String locale,
    required String rulesVersion,
    required bool age16,
  }) async {
    final response = await _send(
      'PUT',
      '/social/profile',
      body: {
        'handle': handle,
        'display_name': displayName,
        'avatar': avatar,
        'locale': locale,
        'rules_version': rulesVersion,
        'age_16': age16,
      },
      integrity: true,
    );
    return _parse(response, SocialMe.fromJson);
  }

  /// Uploads a photo and returns its media id.
  Future<String> uploadMedia(Uint8List jpeg) async {
    final response = await _send(
      'POST',
      '/social/media',
      bytes: jpeg,
      integrity: true,
      timeout: _uploadTimeout,
    );
    return _parse(response, (json) {
      final id = json is Map<String, dynamic> ? json['id'] : null;
      if (id is String && id.isNotEmpty) return id;
      throw const ShowcaseFormatException('missing id');
    });
  }

  Future<MyPost> submitPost({
    required Map<String, dynamic> payload,
    required String mediaId,
    required bool includeNutrition,
    required bool rightsConfirmed,
    String? dishRef,
  }) async {
    final response = await _send(
      'POST',
      '/social/posts',
      body: {
        'audience': 'everyone',
        'payload': payload,
        'media_id': mediaId,
        'include_nutrition': includeNutrition,
        'rights_confirmed': rightsConfirmed,
        if (dishRef != null) 'dish_ref': dishRef,
      },
      integrity: true,
    );
    final title = payload['title'];
    return _parse(
      response,
      (json) =>
          MyPost.fromJson(json, fallbackTitle: title is String ? title : null),
    );
  }

  Future<List<MyPost>> myPosts() async {
    final response = await _send('GET', '/social/posts/mine');
    return _parse(response, (json) {
      final posts = json is Map<String, dynamic> ? json['posts'] : null;
      if (posts is! List) throw const ShowcaseFormatException('missing posts');
      return posts.map(MyPost.fromJson).toList(growable: false);
    });
  }

  Future<void> deletePost(String id) async {
    await _send('DELETE', '/social/posts/${Uri.encodeComponent(id)}');
  }

  /// Leaves the community: the server deletes the profile, every post and
  /// photo; the account stays.
  Future<void> leaveCommunity() async {
    await _send('DELETE', '/social/profile', integrity: true);
  }

  T _parse<T>(http.Response response, T Function(Object?) parse) {
    try {
      return parse(jsonDecode(response.body));
    } on ShowcaseFormatException catch (error) {
      throw ShowcaseException('platepal_bad_response', 200, error.message);
    } on Object {
      throw const ShowcaseException('platepal_bad_response', 200);
    }
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Uint8List? bytes,
    bool integrity = false,
    Duration timeout = _timeout,
  }) async {
    if (!await _settings.enabled()) throw const CommunityDisabledException();
    final token = await _account.sessionToken();
    if (token == null) {
      throw const ShowcaseException(
        'platepal_login_required',
        401,
        'Sign in to your PlatePal account first.',
      );
    }
    final uri = Uri.parse('${PlatePalAccountService.baseUrl}$path');
    final encoded = body == null ? null : jsonEncode(body);
    final headers = <String, String>{
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      if (encoded != null) 'Content-Type': 'application/json',
      if (bytes != null) 'Content-Type': 'image/jpeg',
    };
    if (integrity) {
      final proof =
          bytes != null
              ? await PlayIntegrityService.instance.tokenForBytes(bytes)
              : await PlayIntegrityService.instance.tokenFor(encoded ?? '');
      if (proof != null) headers[integrityHeader] = proof;
    }
    final client = _httpClient;
    final Object? payload = bytes ?? encoded;
    final http.Response response;
    try {
      final future = switch (method) {
        'GET' =>
          client != null
              ? client.get(uri, headers: headers)
              : http.get(uri, headers: headers),
        'DELETE' =>
          client != null
              ? client.delete(uri, headers: headers)
              : http.delete(uri, headers: headers),
        'PUT' =>
          client != null
              ? client.put(uri, headers: headers, body: payload)
              : http.put(uri, headers: headers, body: payload),
        _ =>
          client != null
              ? client.post(uri, headers: headers, body: payload)
              : http.post(uri, headers: headers, body: payload),
      };
      response = await future.timeout(timeout);
    } on TimeoutException {
      throw const ShowcaseException('platepal_timeout', 0);
    } on http.ClientException {
      throw const ShowcaseException('platepal_network', 0);
    }
    if (response.statusCode != 200) _throwHttp(response);
    return response;
  }

  Never _throwHttp(http.Response response) {
    var code =
        response.statusCode == 413
            ? 'platepal_image_too_large'
            : 'platepal_error';
    String? message;
    try {
      final decoded = jsonDecode(response.body);
      final error = decoded is Map<String, dynamic> ? decoded['error'] : null;
      if (error is Map<String, dynamic>) {
        code = '${error['code'] ?? code}';
        final text = error['message'];
        if (text is String) message = text;
      }
    } on FormatException {
      // Keep the status-based code.
    }
    throw ShowcaseException(code, response.statusCode, message);
  }
}
