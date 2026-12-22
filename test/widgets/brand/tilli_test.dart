import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/chat/chat_welcome.dart';
import 'package:platepal_tracker/components/community/post_card.dart';
import 'package:platepal_tracker/models/showcase_post.dart';
import 'package:platepal_tracker/components/ui/empty_state_widget.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/widgets/brand/tilli_snack_bar.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:platepal_tracker/themes/app_theme.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

Future<void> _loadFonts() async {
  final String flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  final File icons = File('assets/fonts/PlatePalTrackerIcons.ttf');
  await (FontLoader('PlatePalTrackerIcons')..addFont(
    Future<ByteData>.value(ByteData.sublistView(icons.readAsBytesSync())),
  )).load();
  final File roboto = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );
  if (roboto.existsSync()) {
    await (FontLoader('Roboto')..addFont(
      Future<ByteData>.value(ByteData.sublistView(roboto.readAsBytesSync())),
    )).load();
  }
}

Widget _app(
  AppTheme theme,
  Widget child, {
  bool reduceMotion = false,
  String locale = 'en',
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme.materialTheme.copyWith(
      textTheme: theme.materialTheme.textTheme.apply(fontFamily: 'Roboto'),
      // The app's button style sets no font family, so the test font has to be
      // given explicitly or the label renders as Ahem boxes.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: theme.materialTheme.elevatedButtonTheme.style?.copyWith(
          textStyle: const WidgetStatePropertyAll<TextStyle>(
            TextStyle(
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    ),
    builder:
        (BuildContext context, Widget? c) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: c!,
        ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: Locale(locale),
    home: Scaffold(body: child),
  );
}

void _copyShot(String golden) {
  final String? out = Platform.environment['SCREENSHOT_DIR'];
  final File f = File('test/widgets/brand/goldens/$golden');
  if (out != null && out.isNotEmpty && f.existsSync()) {
    Directory(out).createSync(recursive: true);
    f.copySync('$out/$golden');
  }
}

Widget _posesSheet() {
  return ColoredBox(
    color: Theme.of(_ctx!).scaffoldBackgroundColor,
    child: Wrap(
      children: <Widget>[
        for (final TilliPose p in TilliPose.values)
          SizedBox(
            width: 130,
            height: 130,
            child: Tilli(pose: p, size: 120, animate: false),
          ),
      ],
    ),
  );
}

BuildContext? _ctx;

void main() {
  setUpAll(_loadFonts);

  test('every pose has a light and a dark asset', () {
    for (final TilliPose p in TilliPose.values) {
      expect(File(p.lightPath).existsSync(), isTrue, reason: p.lightPath);
      expect(File(p.darkPath).existsSync(), isTrue, reason: p.darkPath);
    }
    expect(TilliPose.values.length, 23);
  });

  testWidgets('Tilli picks the artwork from the theme brightness', (
    WidgetTester tester,
  ) async {
    for (final AppTheme theme in <AppTheme>[AppThemes.light, AppThemes.dark]) {
      await tester.pumpWidget(
        _app(theme, const Tilli(pose: TilliPose.fork, animate: false)),
      );
      await tester.pumpAndSettle();
      final String expected =
          theme.isDark ? TilliPose.fork.darkPath : TilliPose.fork.lightPath;
      final SvgPicture svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect((svg.bytesLoader as SvgAssetLoader).assetName, expected);
    }
  });

  testWidgets('Tilli is decorative by default and labelled on request', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(AppThemes.dark, const Tilli(pose: TilliPose.fork, animate: false)),
    );
    expect(find.bySemanticsLabel('Tilli waves'), findsNothing);
    await tester.pumpWidget(
      _app(
        AppThemes.dark,
        const Tilli(
          pose: TilliPose.wave,
          animate: false,
          semanticLabel: 'Tilli waves',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Tilli waves'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('pop-in runs in 320 ms and is skipped with reduced motion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(AppThemes.dark, const Tilli()));
    expect(find.byType(TweenAnimationBuilder<double>), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 320));
    await tester.pumpWidget(
      _app(AppThemes.dark, const Tilli(), reduceMotion: true),
    );
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
  });

  for (final AppTheme theme in <AppTheme>[AppThemes.dark, AppThemes.light]) {
    final String mode = theme.isDark ? 'dark' : 'light';

    testWidgets('meals empty state $mode', (WidgetTester tester) async {
      await _loadFonts();
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(360 * 2, 640 * 2);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          theme,
          EmptyStateWidget(
            icon: AppIcons.cutlery,
            pose: TilliPose.fork,
            title: 'No dishes yet',
            subtitle:
                'Add your first one: scan a barcode, search a product or type it in.',
            actionLabel: 'Create dish',
            onAction: () {},
            secondaryActions: <Widget>[
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(AppIcons.barcodeScan),
                label: const Text('Scan barcode'),
              ),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(AppIcons.search),
                label: const Text('Search food'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/meals_empty_$mode.png'),
      );
      _copyShot('meals_empty_$mode.png');
    });

    testWidgets('chat welcome $mode', (WidgetTester tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(360 * 2, 700 * 2);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(theme, ChatWelcome(onActionTap: (_) {})));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/chat_welcome_$mode.png'),
      );
      _copyShot('chat_welcome_$mode.png');
    });

    testWidgets('snack bar $mode', (WidgetTester tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(360 * 2, 200 * 2);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          theme,
          Builder(
            builder:
                (BuildContext context) => TextButton(
                  onPressed:
                      () => ScaffoldMessenger.of(context).showSnackBar(
                        tilliSnackBar('Import fertig: 12 Einträge übernommen.'),
                      ),
                  child: const Text('go'),
                ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/snack_bar_$mode.png'),
      );
      _copyShot('snack_bar_$mode.png');
    });

    testWidgets('pose sheet $mode', (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(130 * 5, 130 * 5);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          theme,
          Builder(
            builder: (BuildContext context) {
              _ctx = context;
              return _posesSheet();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/poses_$mode.png'),
      );
      _copyShot('poses_$mode.png');
    });

    testWidgets('community post card $mode', (WidgetTester tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(360 * 2, 420 * 2);
      addTearDown(tester.view.reset);
      final ShowcasePost post = ShowcasePost.fromJson(<String, dynamic>{
        'id': 'aaaaaaaaaaaa',
        'origin': 'tracker',
        'title': 'Linsen-Dal mit Reis',
        'servings': 2,
        'ingredients': <Object>[],
        'nutrition': <String, dynamic>{
          'calories': 1130,
          'protein': 52,
          'carbs': 190,
          'fat': 14,
        },
        'author': <String, dynamic>{'public_id': 'mara', 'name': 'mara'},
        'published_at': '2026-12-22T08:00:00Z',
      });
      await tester.pumpWidget(
        _app(
          theme,
          ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              PostCard(
                post: post,
                now: DateTime.utc(2026, 12, 22, 10),
                onOpen: () {},
                onAdd: () {},
                onMenu: (_) {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/post_card_$mode.png'),
      );
      _copyShot('post_card_$mode.png');
    });
  }
}
