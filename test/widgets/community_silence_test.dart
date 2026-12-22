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
  // above cannot see image traffic. This source scan is a tripwire, not proof:
  // it keeps the community's paths, base URL and image URLs inside the
  // community code, whose every call checks the switch. Files that use
  // `baseUrl` or CachedNetworkImage for other things are listed by name, so a
  // new file has to be added here on purpose.
  test(
    'only the community code names community paths or draws post images',
    () {
      final files = {
        for (final entity in Directory('lib').listSync(recursive: true))
          if (entity is File && entity.path.endsWith('.dart'))
            entity.path: entity.readAsStringSync(),
      };
      expect(communityTripwire(files), isEmpty);
    },
  );

  test('the tripwire flags the ways a screen could reach the community', () {
    List<String> flagged(String code) =>
        communityTripwire({'lib/screens/x.dart': code});
    expect(flagged("final u = '/v1/showcase/posts';"), isNotEmpty);
    expect(flagged('final u = "\$base/showcase/posts";'), isNotEmpty);
    expect(flagged("final u = base + '/social/me';"), isNotEmpty);
    expect(flagged('final i = post.image; show(i.card);'), isNotEmpty);
    expect(flagged('Image.network(p.image.og)'), isNotEmpty);
    expect(flagged('final x = ShowcaseImage;'), isNotEmpty);
    expect(flagged('final u = PlatePalAccountService.baseUrl;'), isNotEmpty);
    expect(flagged('CachedNetworkImage(imageUrl: u)'), isNotEmpty);
    expect(flagged('final ok = 1;'), isEmpty);
    expect(
      communityTripwire({
        'lib/components/community/post_card.dart': 'i.card; CachedNetworkImage',
      }),
      isEmpty,
    );
  });
}

const _communityDirs = [
  'lib/services/community/',
  'lib/components/community/',
  'lib/screens/community/',
];
const _modelFile = 'lib/models/showcase_post.dart';
const _baseUrlOrImageAllowed = {
  'lib/services/account/platepal_account_service.dart',
  'lib/services/ai/model_check_service.dart',
  'lib/services/ai/ai_report_service.dart',
  'lib/services/chat/openai_service.dart',
  'lib/services/open_food_facts_service.dart',
  'lib/screens/settings/contributors_screen.dart',
  'lib/screens/settings/api_key_settings_screen.dart',
  'lib/components/scanner/product_search_screen.dart',
  'lib/components/chat/bot_avatar.dart',
  'lib/components/chat/user_avatar.dart',
};
const _imageNameAllowed = {'lib/themes/app_theme.dart'};

/// Offences in [files] (path to source), see the tests above.
List<String> communityTripwire(Map<String, String> files) {
  final communityPath = RegExp(
    r'''[/'"](showcase|social|media|reports)([^A-Za-z0-9_]|$)''',
  );
  final imageName = RegExp(r'ShowcaseImage|(?<!AppIcons)\.image\b|\.(card|full|og)\b');
  final baseOrCache = RegExp(r'[bB]aseUrl|CachedNetworkImage');
  final offenders = <String>[];
  files.forEach((path, text) {
    if (path.startsWith('lib/l10n/')) return;
    if (_communityDirs.any(path.startsWith)) return;
    if (communityPath.hasMatch(text)) {
      offenders.add('$path names a community path');
    }
    if (path != _modelFile &&
        !_imageNameAllowed.contains(path) &&
        imageName.hasMatch(text)) {
      offenders.add('$path touches a post image');
    }
    if (path != _modelFile &&
        !_baseUrlOrImageAllowed.contains(path) &&
        baseOrCache.hasMatch(text)) {
      offenders.add('$path uses a base URL or CachedNetworkImage');
    }
  });
  return offenders;
}
