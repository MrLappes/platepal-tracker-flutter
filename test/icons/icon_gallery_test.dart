// Contact sheet of the PlatePal Tracker icon set, for design review.
//
//   tool/icons/preview.sh            (build the font, render, copy PNGs)
//
// Each cell shows the Material icon it replaces (grey, from
// tool/icons/material_map.json via material_map.g.dart), then the new icon at
// 24 px and 48 px. Rendered light and dark.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

import 'material_map.g.dart';

const int _columns = 8;
const double _cellW = 150;
const double _cellH = 112;

Future<void> _loadFonts() async {
  final File icons = File('assets/fonts/PlatePalTrackerIcons.ttf');
  await (FontLoader('PlatePalTrackerIcons')..addFont(
    Future<ByteData>.value(ByteData.sublistView(icons.readAsBytesSync())),
  )).load();
  // Material icons for the "replaces" column.
  final String flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  final File material = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (material.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(
      Future<ByteData>.value(ByteData.sublistView(material.readAsBytesSync())),
    )).load();
  }
}

Widget _sheet(Brightness brightness) {
  final bool dark = brightness == Brightness.dark;
  final Color bg = dark ? const Color(0xFF1E1A1D) : const Color(0xFFFFF8F6);
  final Color fg = dark ? const Color(0xFFF4DDE6) : const Color(0xFF2A1F27);
  final Color accent = dark ? const Color(0xFFFFB0D6) : const Color(0xFFB4307E);
  final Map<String, List<IconData>> replaced = <String, List<IconData>>{};
  for (final (String _, IconData m, String name) in materialToApp) {
    replaced.putIfAbsent(name, () => <IconData>[]).add(m);
  }
  final List<MapEntry<String, IconData>> icons = AppIcons.all.entries.toList();
  return Directionality(
    textDirection: TextDirection.ltr,
    child: ColoredBox(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          children: <Widget>[
            for (final MapEntry<String, IconData> e in icons)
              SizedBox(
                width: _cellW,
                height: _cellH,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        for (final IconData m
                            in (replaced[e.key] ?? const <IconData>[]).take(2))
                          Icon(m, size: 18, color: fg.withValues(alpha: 0.35)),
                        const SizedBox(width: 8),
                        Icon(e.value, size: 24, color: fg),
                        const SizedBox(width: 10),
                        Icon(e.value, size: 48, color: accent),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      e.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: fg),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  for (final Brightness b in Brightness.values) {
    testWidgets('icon gallery ${b.name}', (WidgetTester tester) async {
      final int rows = (AppIcons.all.length / _columns).ceil();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(
        _columns * _cellW + 24,
        rows * _cellH + 24,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_sheet(b));
      await expectLater(
        find.byType(ColoredBox).first,
        matchesGoldenFile('goldens/icon_gallery_${b.name}.png'),
      );
      final String? out = Platform.environment['SCREENSHOT_DIR'];
      final File golden = File('test/icons/goldens/icon_gallery_${b.name}.png');
      if (out != null && out.isNotEmpty && golden.existsSync()) {
        Directory(out).createSync(recursive: true);
        golden.copySync('$out/icon_gallery_${b.name}.png');
      }
    });
  }

  test('the Material map only points to existing PlatePal icons', () {
    for (final (String m, IconData _, String name) in materialToApp) {
      expect(AppIcons.all.containsKey(name), isTrue, reason: '$m -> $name');
    }
  });
}
