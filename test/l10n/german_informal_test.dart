import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The app speaks German informally ("du"). "Sie" is only allowed where it
/// means "they/it".
void main() {
  test('app_de.arb has no formal address', () {
    final Map<String, dynamic> arb =
        json.decode(File('lib/l10n/app_de.arb').readAsStringSync())
            as Map<String, dynamic>;
    final RegExp formal = RegExp(
      r'\b(Sie|Ihr|Ihre|Ihren|Ihrem|Ihrer|Ihres|Ihnen)\b',
    );
    // Keys where "Sie" is the plural/neutral pronoun for a noun just named.
    const Set<String> allowed = <String>{
      'screensPrivacyExternalBody',
      'componentsAiNoticeData',
    };
    final List<String> hits = <String>[];
    for (final MapEntry<String, dynamic> e in arb.entries) {
      if (e.key.startsWith('@') || e.value is! String) continue;
      if (allowed.contains(e.key)) continue;
      if (formal.hasMatch(e.value as String)) hits.add(e.key);
    }
    expect(hits, isEmpty, reason: 'Use du/dein: $hits');
  });
}
