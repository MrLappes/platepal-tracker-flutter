import 'dart:convert';

/// Helpers for reading JSON that a language model returned as plain text.
///
/// Models regularly wrap their JSON in a markdown code fence or add a short
/// sentence before or after it, even when asked for bare JSON.
class ModelJson {
  ModelJson._();

  static final RegExp _fence = RegExp(
    r'```[ \t]*[A-Za-z0-9_-]*[ \t]*\r?\n?([\s\S]*?)```',
  );

  /// Returns the first JSON object found in [text], or null if there is none.
  ///
  /// Handles bare objects, objects inside ``` or ```json fences and objects
  /// surrounded by prose.
  static Map<String, dynamic>? extractObject(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;

    final direct = _decodeObject(trimmed);
    if (direct != null) return direct;

    for (final match in _fence.allMatches(trimmed)) {
      final inner = match.group(1)?.trim() ?? '';
      final decoded = _decodeObject(inner) ?? _scanForObject(inner);
      if (decoded != null) return decoded;
    }

    return _scanForObject(trimmed);
  }

  /// Whether [text] looks like a (possibly broken or fenced) JSON object
  /// rather than a normal chat message.
  static bool looksLikeJsonObject(String text) {
    var t = text.trim();
    if (t.startsWith('```')) {
      t = t.replaceFirst(RegExp(r'^```[ \t]*[A-Za-z0-9_-]*[ \t]*\r?\n?'), '');
      t = t.trim();
    }
    return t.startsWith('{');
  }

  static Map<String, dynamic>? _decodeObject(String s) {
    try {
      final decoded = jsonDecode(s);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return null;
  }

  /// Finds the first balanced `{...}` span that decodes to an object.
  static Map<String, dynamic>? _scanForObject(String s) {
    var from = 0;
    while (true) {
      final start = s.indexOf('{', from);
      if (start == -1) return null;
      final end = _matchingBrace(s, start);
      if (end != -1) {
        final decoded = _decodeObject(s.substring(start, end + 1));
        if (decoded != null) return decoded;
      }
      from = start + 1;
    }
  }

  static int _matchingBrace(String s, int start) {
    var depth = 0;
    var inString = false;
    var escaped = false;
    for (var i = start; i < s.length; i++) {
      final c = s[i];
      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (c == r'\') {
          escaped = true;
        } else if (c == '"') {
          inString = false;
        }
        continue;
      }
      if (c == '"') {
        inString = true;
      } else if (c == '{') {
        depth++;
      } else if (c == '}') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }
}
