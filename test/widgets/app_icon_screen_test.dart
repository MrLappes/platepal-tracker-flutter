import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/screens/settings/app_icon_screen.dart';
import 'package:platepal_tracker/services/app_icon_service.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(
      () => messenger.setMockMethodCallHandler(AppIconService.channel, null));

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AppIconScreen(),
    ));
    await tester.pumpAndSettle();
  }

  Finder selectedTile(AppIconChoice choice) => find.descendant(
      of: find.byKey(ValueKey('app-icon-${choice.name}')),
      matching: find.byIcon(AppIcons.checkCircleFilled));

  testWidgets('marks the current icon and selects another one', (tester) async {
    final List<Object?> selected = [];
    messenger.setMockMethodCallHandler(AppIconService.channel, (call) async {
      if (call.method == 'current') return 'neon';
      selected.add(call.arguments);
      return null;
    });
    await pumpPage(tester);
    expect(selectedTile(AppIconChoice.neon), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('app-icon-pixel')));
    await tester.pumpAndSettle();
    expect(selected, ['pixel']);
    expect(selectedTile(AppIconChoice.pixel), findsOneWidget);
    expect(selectedTile(AppIconChoice.neon), findsNothing);
  });

  testWidgets('goes back to the old icon when switching fails', (tester) async {
    messenger.setMockMethodCallHandler(AppIconService.channel, (call) async {
      if (call.method == 'current') return 'classic';
      throw PlatformException(code: 'unknown_icon');
    });
    await pumpPage(tester);
    await tester.tap(find.byKey(const ValueKey('app-icon-beast')));
    await tester.pumpAndSettle();
    expect(selectedTile(AppIconChoice.classic), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  test('every icon has a launcher alias, resources and a preview', () {
    const String main = 'android/app/src/main';
    final String manifest = File('$main/AndroidManifest.xml').readAsStringSync();
    final String switcher =
        File('$main/kotlin/com/platepal/platepal_tracker/AppIconSwitcher.kt').readAsStringSync();
    final Iterable<RegExpMatch> aliases = RegExp(
            r'<activity-alias\s+android:name="\.(\w+)"[^>]*android:icon="@mipmap/(\w+)"\s+android:enabled="(\w+)"')
        .allMatches(manifest);
    expect(aliases, hasLength(AppIconChoice.values.length));
    // Home screen shortcuts of earlier versions point to .MainActivity.
    expect(aliases.where((a) => a[3] == 'true').map((a) => a[1]), ['MainActivity']);

    for (final AppIconChoice choice in AppIconChoice.values) {
      expect(File(choice.preview).existsSync(), isTrue, reason: choice.preview);
      if (choice == AppIconChoice.classic) continue;
      final RegExpMatch alias = aliases
          .singleWhere((a) => a[2] == 'ic_launcher_${choice.name}');
      expect(switcher, contains('"${choice.name}" to "${alias[1]}"'));
      expect(File('$main/res/mipmap-anydpi-v26/${alias[2]}.xml').existsSync(),
          isTrue);
      for (final String layer in ['background', 'foreground', 'monochrome']) {
        expect(File('$main/res/drawable-xxxhdpi/${alias[2]}_$layer.png')
            .existsSync(), isTrue);
      }
    }
  });
}
