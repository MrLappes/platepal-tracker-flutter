import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/screens/main_navigation_screen.dart';

import 'package:platepal_tracker/themes/app_icons.dart';

import 'package:platepal_tracker/components/scanner/product_search_screen.dart';

import '../helpers/recording_http_client.dart';
import '../helpers/whole_app.dart';

void main() {
  testWidgets(
    'with the community off, start, search, dish form and menu make no showcase or social request',
    (tester) async {
      final client = RecordingHttpClient();
      await withHttpClient(client, () async {
        await pumpWholeApp(tester, httpClient: client);
        expect(find.byType(MainNavigationScreen), findsOneWidget);

        for (final route in [
          '/',
          '/calendar',
          '/chat',
          '/menu',
          '/meals',
          '/meal-plan',
          '/settings/account',
          '/settings/legal',
          '/settings/import-data',
        ]) {
          await goTo(tester, route);
        }

        await goTo(tester, '/dishes/create');
        // The dish form's own search entry (an ingredient sheet) ...
        final search = find.byIcon(AppIcons.search);
        await tester.ensureVisible(search);
        await tester.tap(search);
        await settleBriefly(tester);
        // ... and the product search screen, which asks Open Food Facts.
        final navigator = tester.state<NavigatorState>(
          find.byType(Navigator).first,
        );
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => ProductSearchScreen(onProductSelected: (_) {}),
          ),
        );
        await settleBriefly(tester);
        await tester.enterText(
          find
              .descendant(
                of: find.byType(ProductSearchScreen),
                matching: find.byType(EditableText),
              )
              .first,
          'linsen',
        );
        await tester.pump(const Duration(seconds: 2));
        await settleBriefly(tester);
      });

      // The recorder did see the app: the product search asked Open Food
      // Facts, so an empty community list is not an empty recorder.
      expect(client.requests, isNotEmpty);
      expect(client.communityRequests, isEmpty);
    },
  );

  // CachedNetworkImage loads through its own HTTP client, so the recorder
  // above cannot see image traffic. Instead this pins the structure that keeps
  // it silent: only lib/services/community and the post model may name a
  // showcase, social, media or report path, and only the community UI may draw
  // a post image, so no image of the community is requested by a screen that
  // does not check the switch.
  test('only the community code names community paths or draws post images', () {
    final paths = RegExp(
      r"/v1/(showcase|social|media|reports)|'/(showcase|social|media|reports)\b",
    );
    final images = RegExp(r'\.image\.(card|full)\b|ShowcaseImage');
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path;
      final text = entity.readAsStringSync();
      final inServices = path.startsWith('lib/services/community/');
      final inUi =
          path.startsWith('lib/components/community/') ||
          path.startsWith('lib/screens/community/');
      final isModel = path == 'lib/models/showcase_post.dart';
      if (paths.hasMatch(text) && !inServices) {
        offenders.add('$path names a community path');
      }
      if (images.hasMatch(text) && !inUi && !inServices && !isModel) {
        offenders.add('$path draws a post image');
      }
    }
    expect(offenders, isEmpty);
  });
}
