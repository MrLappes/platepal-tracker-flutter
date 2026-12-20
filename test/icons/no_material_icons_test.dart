import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the PlatePal Tracker icon set: app code must use `AppIcons.*`, not the
/// Material `Icons.*` class. FontAwesome and Cupertino icons are allowed.
void main() {
  test('lib/ uses no Material Icons.* constants', () {
    final RegExp materialIcon = RegExp(r'\bIcons\.[a-z]');
    final RegExp allowed = RegExp(r'(FontAwesomeIcons|CupertinoIcons)\.');
    final List<String> hits = <String>[];

    final Directory lib = Directory('lib');
    expect(
      lib.existsSync(),
      isTrue,
      reason: 'run flutter test from the repo root',
    );
    for (final FileSystemEntity entity in lib.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final List<String> lines = entity.readAsLinesSync();
      for (int i = 0; i < lines.length; i++) {
        final String line = lines[i];
        for (final RegExpMatch m in materialIcon.allMatches(line)) {
          // Ignore matches that are part of FontAwesomeIcons. / CupertinoIcons.
          final int start = m.start;
          final bool isAllowed = allowed
              .allMatches(line)
              .any((RegExpMatch a) => start >= a.start && start < a.end);
          if (!isAllowed) {
            hits.add(
              '${entity.path.replaceAll('\\', '/')}:${i + 1}: ${line.trim()}',
            );
          }
        }
      }
    }

    expect(
      hits,
      isEmpty,
      reason: 'Use AppIcons.* instead of Icons.*:\n${hits.join('\n')}',
    );
  });
}
