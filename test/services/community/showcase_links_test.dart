import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/services/community/showcase_links.dart';
import 'package:platepal_tracker/services/data/platepal_dish_import.dart';

void main() {
  test('the accepted forms resolve to the post route', () {
    for (final link in [
      'https://plate-pal.de/go/track/abcdefghijkl',
      'https://plate-pal.de/recipes/p/abcdefghijkl',
      'https://www.plate-pal.de/go/track/abcdefghijkl?utm=x',
      'https://PLATE-PAL.de/recipes/p/abcdefghijkl/',
      'platepaltracker://post/abcdefghijkl',
    ]) {
      expect(
        showcaseRedirect(Uri.parse(link)),
        '/community/post/abcdefghijkl?link=1',
        reason: link,
      );
    }
  });

  test('ids of 1 to 64 URL-safe characters are accepted', () {
    expect(
      showcasePostIdFromLink(Uri.parse('https://plate-pal.de/recipes/p/a')),
      'a',
    );
    final longest = 'A_-' * 21 + 'z';
    expect(longest.length, 64);
    expect(
      showcasePostIdFromLink(Uri.parse('platepaltracker://post/$longest')),
      longest,
    );
  });

  test('hostile and near-miss links resolve to nothing', () {
    for (final link in [
      'https://plate-pal.de.evil.example/go/track/abcdefghijkl',
      'https://evilplate-pal.de/recipes/p/abcdefghijkl',
      'http://plate-pal.de/go/track/abcdefghijkl',
      'https://plate-pal.de/go/track/${'a' * 65}',
      'https://plate-pal.de/go/track/',
      'https://plate-pal.de/go/track/..%2Fx',
      'https://plate-pal.de/go/track/abcdefghij%2F',
      'https://plate-pal.de/go/track/abc%20def',
      'https://plate-pal.de/recipes/p/abc.def',
      'https://plate-pal.de/recipes/p/abcdefghijkl/extra',
      'https://plate-pal.de/recipes/abcdefghijkl',
      'platepaltracker://post/',
      'platepaltracker://post/abc/def',
      'platepaltracker://elsewhere/abcdefghijkl',
      'https://plate-pal.de/wiki/recipes/dal',
      'https://user@plate-pal.de/go/track/abcdefghijkl',
      'https://plate-pal.de:8443/go/track/abcdefghijkl',
      'ftp://plate-pal.de/go/track/abcdefghijkl',
    ]) {
      expect(showcaseRedirect(Uri.parse(link)), isNull, reason: link);
      expect(showcasePostIdFromLink(Uri.parse(link)), isNull, reason: link);
    }
  });

  test('the existing import-dish and connect links still resolve', () {
    final import = Uri.parse('platepaltracker://import-dish?d=abc');
    expect(platePalImportRedirect(import), '/import-dish?d=abc');
    expect(platePalInitialLocation(import.toString()), '/import-dish?d=abc');
    expect(
      platePalInitialLocation('platepaltracker://connect-platepal'),
      '/settings/platepal',
    );
    expect(showcaseRedirect(import), isNull);
  });

  test('a cold-start showcase link becomes the initial location', () {
    expect(
      platePalInitialLocation('https://plate-pal.de/recipes/p/abc_-9'),
      '/community/post/abc_-9?link=1',
    );
    expect(platePalInitialLocation('/'), isNull);
  });

  test('the manifest verifies /go/track/ and not /recipes/p/', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:autoVerify="true"'));
    expect(
      manifest,
      contains('android:host="plate-pal.de" android:pathPrefix="/go/track/"'),
    );
    expect(manifest, isNot(contains('/recipes/p/"')));
  });

  test('every link filter lives in the real activity, never in an alias', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final activity = RegExp(
      r'<activity\s+android:name="\.TrackerActivity"[\s\S]*?</activity>',
    ).firstMatch(manifest);
    expect(activity, isNotNull);
    final body = activity!.group(0)!;
    expect(body, contains('android:pathPrefix="/go/track/"'));
    expect(body, contains('android:autoVerify="true"'));
    expect(body, contains('android:scheme="platepaltracker"'));
    final aliases = RegExp(
      r'<activity-alias[\s\S]*?</activity-alias>',
    ).allMatches(manifest);
    for (final alias in aliases) {
      expect(alias.group(0), isNot(contains('android:scheme')));
      expect(alias.group(0), isNot(contains('/go/track/')));
    }
  });
}
