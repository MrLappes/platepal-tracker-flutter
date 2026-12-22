import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/showcase_post.dart';
import '../account/platepal_account_service.dart';
import 'community_settings.dart';

/// The community is off, so nothing was sent.
class CommunityDisabledException implements Exception {
  const CommunityDisabledException();

  @override
  String toString() => 'The community is turned off.';
}

/// The post was public once and is not any more (HTTP 410).
class ShowcaseGoneException implements Exception {
  const ShowcaseGoneException();

  @override
  String toString() => 'This post is no longer public.';
}

/// Any other failure: a server error code, a timeout or an answer the app
/// cannot read. [status] is 0 when no HTTP answer arrived.
class ShowcaseException implements Exception {
  const ShowcaseException(this.code, this.status, [this.message]);

  final String code;
  final int status;
  final String? message;

  bool get isNotFound => status == 404;

  @override
  String toString() => message ?? 'Showcase request failed ($code).';
}

/// What a person tells us about a post or profile. Maps to `POST /v1/reports`.
class ReportDraft {
  const ReportDraft({
    required this.targetType,
    required this.targetId,
    required this.category,
    required this.goodFaith,
    this.explanation,
    this.legalReason,
    this.name,
    this.email,
    this.lang,
  });

  /// `post` or `profile`.
  final String targetType;
  final String targetId;
  final String category;

  /// The reporter's own statement that the report is made in good faith
  /// (DSA Art. 16(2)(d)). The UI sets it from an explicit confirmation; the
  /// API refuses to send a report without it.
  final bool goodFaith;
  final String? explanation;
  final String? legalReason;

  /// Required by the server when the reporter is not signed in.
  final String? name;
  final String? email;

  /// The language of the reporter's app (`de`, `en` or `es`); the server
  /// answers in it and falls back to English.
  final String? lang;
}

/// Public showcase reads, the import counter and reports.
///
/// This is the only place that enforces the silence rule: while the community
/// is off every call throws [CommunityDisabledException] before a request is
/// built. Two things are allowed while it is off, both because the user asked
/// for exactly one post (opened from a link): that single post fetch
/// (`post(id, userAskedForThisPost: true)`) and a report about that post
/// (`report(draft, openedFromLink: true)`, post targets only).
class ShowcaseApi {
  ShowcaseApi({
    http.Client? httpClient,
    CommunitySettings? settings,
    PlatePalAccountService? account,
  }) : _httpClient = httpClient,
       _settings = settings ?? const CommunitySettings(),
       _account = account ?? PlatePalAccountService(httpClient: httpClient);

  static const Duration _timeout = Duration(seconds: 30);

  final http.Client? _httpClient;
  final CommunitySettings _settings;
  final PlatePalAccountService _account;

  Future<ShowcasePage> feed({String? cursor, String? lang, String? origin}) {
    return _get(
      '/showcase/posts',
      query: {
        if (cursor != null) 'cursor': cursor,
        if (lang != null) 'lang': lang,
        if (origin != null) 'origin': origin,
      },
      parse: ShowcasePage.fromJson,
    );
  }

  /// One public post. With [userAskedForThisPost] (the user opened a link to
  /// it) the request is sent even while the community is off.
  Future<ShowcasePost> post(String id, {bool userAskedForThisPost = false}) {
    return _get(
      '/showcase/posts/${Uri.encodeComponent(id)}',
      parse: ShowcasePost.fromJson,
      allowWhileOff: userAskedForThisPost,
    );
  }

  Future<ShowcaseAuthorPage> author(String publicId, {String? cursor}) {
    return _get(
      '/showcase/authors/${Uri.encodeComponent(publicId)}',
      query: {if (cursor != null) 'cursor': cursor},
      parse: ShowcaseAuthorPage.fromJson,
    );
  }

  /// Counts one import of the post on the server (once per day and address).
  Future<void> markImported(String id) async {
    await _send(
      'POST',
      '/showcase/posts/${Uri.encodeComponent(id)}/imported',
      body: const <String, dynamic>{},
      previewBearer: true,
    );
  }

  /// Files a report. While the community is off only a report about a post the
  /// user opened from a link is allowed ([openedFromLink], post targets only);
  /// anything else throws [CommunityDisabledException]. A draft without
  /// [ReportDraft.goodFaith] is refused before anything is sent.
  Future<void> report(
    ReportDraft draft, {
    String? bearer,
    bool openedFromLink = false,
  }) async {
    if (!draft.goodFaith) {
      throw const ShowcaseException(
        'platepal_good_faith_required',
        0,
        'Confirm that the report is made in good faith.',
      );
    }
    String? clean(String? value) {
      final text = value?.trim();
      return text == null || text.isEmpty ? null : text;
    }

    await _send(
      'POST',
      '/reports',
      bearer: bearer,
      allowWhileOff: openedFromLink && draft.targetType == 'post',
      body: {
        'target_type': draft.targetType,
        'target_id': draft.targetId,
        'category': draft.category,
        'good_faith': draft.goodFaith,
        if (draft.lang != null) 'lang': draft.lang,
        if (clean(draft.explanation) != null)
          'explanation': clean(draft.explanation),
        if (clean(draft.legalReason) != null)
          'legal_reason': clean(draft.legalReason),
        if (bearer == null && clean(draft.name) != null)
          'name': clean(draft.name),
        if (bearer == null && clean(draft.email) != null)
          'email': clean(draft.email),
      },
    );
  }

  Future<T> _get<T>(
    String path, {
    Map<String, String> query = const {},
    required T Function(Object?) parse,
    bool allowWhileOff = false,
  }) async {
    final response = await _send(
      'GET',
      path,
      query: query,
      allowWhileOff: allowWhileOff,
      previewBearer: true,
    );
    try {
      return parse(jsonDecode(response.body));
    } on ShowcaseFormatException catch (error) {
      throw ShowcaseException('platepal_bad_response', 200, error.message);
    } on Object {
      // Anything hostile JSON can provoke (type, range, format errors).
      throw const ShowcaseException('platepal_bad_response', 200);
    }
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, String> query = const {},
    Map<String, dynamic>? body,
    String? bearer,
    bool allowWhileOff = false,
    bool previewBearer = false,
  }) async {
    if (!allowWhileOff && !await _settings.enabled()) {
      throw const CommunityDisabledException();
    }
    // While the server shows the showcase to admins only (`/social/me` said
    // so), the public reads carry the account's bearer. Otherwise they stay
    // anonymous, as before.
    if (previewBearer && bearer == null && await _settings.showcasePreview()) {
      bearer = await _account.sessionToken();
    }
    var uri = Uri.parse('${PlatePalAccountService.baseUrl}$path');
    if (query.isNotEmpty) uri = uri.replace(queryParameters: query);
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (bearer != null) 'Authorization': 'Bearer $bearer',
    };
    final client = _httpClient;
    final encoded = body == null ? null : jsonEncode(body);
    final http.Response response;
    try {
      final future = switch (method) {
        'GET' =>
          client != null
              ? client.get(uri, headers: headers)
              : http.get(uri, headers: headers),
        _ =>
          client != null
              ? client.post(uri, headers: headers, body: encoded)
              : http.post(uri, headers: headers, body: encoded),
      };
      response = await future.timeout(_timeout);
    } on TimeoutException {
      throw const ShowcaseException('platepal_timeout', 0);
    } on http.ClientException {
      throw const ShowcaseException('platepal_network', 0);
    }
    if (response.statusCode == 410) throw const ShowcaseGoneException();
    if (response.statusCode != 200) _throwHttp(response);
    return response;
  }

  Never _throwHttp(http.Response response) {
    var code = 'platepal_error';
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
      // Keep the generic code.
    }
    throw ShowcaseException(code, response.statusCode, message);
  }
}
