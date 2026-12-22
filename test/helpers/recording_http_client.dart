import 'dart:convert';

import 'package:http/http.dart' as http;

/// An answer for [RecordingHttpClient]: status and JSON-encodable body.
class FakeAnswer {
  const FakeAnswer(this.status, [this.body = '']);

  FakeAnswer.json(Object? value, {int status = 200})
    : this(status, jsonEncode(value));

  final int status;
  final String body;
}

/// Records every request and answers from a map keyed by `path` or
/// `METHOD path`. Anything not in the map gets 404 with an error object.
class RecordingHttpClient extends http.BaseClient {
  RecordingHttpClient([this.answers = const {}]);

  final Map<String, FakeAnswer> answers;
  final List<http.BaseRequest> sent = [];

  List<Uri> get requests => [for (final request in sent) request.url];

  /// Requests whose path is [path] (exact match) or, with a trailing `*`,
  /// starts with it.
  List<http.BaseRequest> requestsTo(String path) {
    final prefix = path.endsWith('*');
    final wanted = prefix ? path.substring(0, path.length - 1) : path;
    return [
      for (final request in sent)
        if (prefix
            ? request.url.path.startsWith(wanted)
            : request.url.path == wanted)
          request,
    ];
  }

  /// Requests to the community endpoints the silence rule covers.
  static final RegExp communityPath = RegExp(
    r'/v1/(social|showcase|media|reports)(/|$)',
  );

  List<Uri> get communityRequests => [
    for (final uri in requests)
      if (communityPath.hasMatch(uri.path)) uri,
  ];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    sent.add(request);
    final answer =
        answers['${request.method} ${request.url.path}'] ??
        answers[request.url.path] ??
        FakeAnswer.json({
          'error': {'code': 'platepal_not_found', 'message': 'Not found.'},
        }, status: 404);
    return http.StreamedResponse(
      Stream.value(utf8.encode(answer.body)),
      answer.status,
      headers: const {'content-type': 'application/json'},
      request: request,
    );
  }
}
