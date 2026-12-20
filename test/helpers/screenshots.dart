import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Where review screenshots go; screenshots are skipped when unset.
String? get screenshotDir {
  final dir = Platform.environment['SCREENSHOT_DIR'];
  return dir == null || dir.isEmpty ? null : dir;
}

/// Loads the icon font and Roboto so screenshots show real glyphs instead
/// of the test font's boxes.
Future<void> loadScreenshotFonts() async {
  final File icons = File('assets/fonts/PlatePalTrackerIcons.ttf');
  await (FontLoader('PlatePalTrackerIcons')..addFont(
    Future<ByteData>.value(ByteData.sublistView(icons.readAsBytesSync())),
  )).load();
  final String flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  final File roboto = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );
  if (roboto.existsSync()) {
    await (FontLoader('Roboto')..addFont(
      Future<ByteData>.value(ByteData.sublistView(roboto.readAsBytesSync())),
    )).load();
  }
}

/// [theme] with Roboto everywhere, for screenshots.
ThemeData screenshotTheme(ThemeData theme) => theme.copyWith(
  textTheme: theme.textTheme.apply(fontFamily: 'Roboto'),
  appBarTheme: theme.appBarTheme.copyWith(
    titleTextStyle: (theme.appBarTheme.titleTextStyle ??
            theme.textTheme.titleLarge)
        ?.copyWith(fontFamily: 'Roboto'),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: theme.elevatedButtonTheme.style?.copyWith(
      textStyle: const WidgetStatePropertyAll<TextStyle>(
        TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w900),
      ),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: theme.filledButtonTheme.style?.copyWith(
      textStyle: const WidgetStatePropertyAll<TextStyle>(
        TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w900),
      ),
    ),
  ),
);

/// Writes the first [RepaintBoundary] above [finder] (or the whole view) to
/// `$SCREENSHOT_DIR/<name>.png`. Does nothing without SCREENSHOT_DIR.
Future<void> takeScreenshot(
  WidgetTester tester,
  String name, {
  Finder? finder,
}) async {
  final dir = screenshotDir;
  if (dir == null) return;
  final element = tester.element(finder ?? find.byType(MaterialApp).first);
  RenderObject? render = element.renderObject;
  while (render != null && render is! RenderRepaintBoundary) {
    render = render.parent;
  }
  final boundary =
      render as RenderRepaintBoundary? ??
      tester.binding.renderViews.first.child! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final ui.Image image = await boundary.toImage(
      pixelRatio: tester.view.devicePixelRatio,
    );
    final ByteData? bytes = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    image.dispose();
    Directory(dir).createSync(recursive: true);
    File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
