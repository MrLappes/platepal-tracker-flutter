import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/utils/legal_links.dart';

String _doc(String name) => File('docs/legal/$name').readAsStringSync();

const _languages = ['de', 'en'];
const _texts = ['privacy', 'terms', 'delete-account', 'community-rules'];

int _sections(String text) =>
    text.split('\n').where((line) => line.startsWith('## ')).length;

void main() {
  test('both languages of every legal text have the same sections', () {
    for (final name in _texts) {
      final de = _doc('$name.de.md');
      final en = _doc('$name.en.md');
      expect(_sections(de), _sections(en), reason: name);
      expect(_sections(en), greaterThan(0), reason: name);
    }
  });

  test('the community rules carry the version the app sends', () {
    for (final lang in _languages) {
      expect(
        _doc('community-rules.$lang.md'),
        contains('Version ${LegalLinks.communityRulesVersion}'),
      );
    }
  });

  test('the backend, the app and the rules name the same version', () {
    final backend = File('ai_backend/social.py').readAsStringSync();
    final match = RegExp(r'RULES_VERSION = "([^"]+)"').firstMatch(backend);
    expect(match, isNotNull);
    expect(match!.group(1), LegalLinks.communityRulesVersion);
  });

  test('the privacy policy and terms carry the terms version', () {
    for (final lang in _languages) {
      for (final name in ['privacy', 'terms']) {
        expect(
          _doc('$name.$lang.md'),
          contains('Version ${LegalLinks.termsVersion}'),
          reason: '$name.$lang',
        );
      }
    }
  });

  test('the privacy policy names the showcase processing', () {
    final en = _doc('privacy.en.md');
    for (final needle in [
      'plate-pal.de/recipes',
      'self-hosted',
      'human',
      'notice',
      '6 months',
      'IP address',
      'media directory',
      'within one hour',
    ]) {
      expect(en, contains(needle), reason: needle);
    }
    final de = _doc('privacy.de.md');
    for (final needle in [
      'plate-pal.de/recipes',
      'selbst betrieben',
      'Mensch',
      'Meldung',
      '6 Monate',
      'IP-Adresse',
      'Medienverzeichnis',
      'innerhalb einer Stunde',
    ]) {
      expect(de, contains(needle), reason: needle);
    }
  });

  test('the terms carry the licence, the rules, moderation and age 16', () {
    final en = _doc('terms.en.md').toLowerCase();
    for (final needle in [
      'non-exclusive',
      'community rules',
      'statement of reasons',
      'moderation',
      'info@plate-pal.de',
      '6 months',
      'cannot be recalled',
      'at least 16 years old',
    ]) {
      expect(en, contains(needle), reason: needle);
    }
    final de = _doc('terms.de.md');
    for (final needle in [
      'nicht ausschließliche',
      'Community-Regeln',
      'Begründung',
      'Moderation',
      'info@plate-pal.de',
      '6 Monate',
      'nicht zurückgeholt',
      'mindestens 16 Jahre',
    ]) {
      expect(de, contains(needle), reason: needle);
    }
  });

  test('the community rules cover redress, the human decision and contact', () {
    final en = _doc('community-rules.en.md');
    for (final needle in [
      'info@plate-pal.de',
      'within 6 months',
      'out-of-court',
      'court',
      'human',
      'newest first',
      'non-exclusive',
      'Leave the community',
      'Report',
      'Block',
      'plate-pal.de/recipes/report',
    ]) {
      expect(en, contains(needle), reason: needle);
    }
    final de = _doc('community-rules.de.md');
    for (final needle in [
      'info@plate-pal.de',
      'innerhalb von 6 Monaten',
      'außergerichtlich',
      'Gericht',
      'Mensch',
      'neueste zuerst',
      'nicht ausschließliche',
      'Community verlassen',
      'Melden',
      'Blockieren',
      'plate-pal.de/recipes/report',
    ]) {
      expect(de, contains(needle), reason: needle);
    }
  });

  test('the texts promise only the report and block the app has', () {
    for (final lang in _languages) {
      final rules = _doc('community-rules.$lang.md');
      expect(rules, isNot(contains('every post and profile')));
      expect(rules, isNot(contains('jedem Beitrag und jedem Profil')));
      expect(rules, contains('info@plate-pal.de'));
    }
    expect(_doc('community-rules.en.md'), contains('on this device'));
    expect(_doc('community-rules.de.md'), contains('auf diesem Gerät'));
    expect(
      File('docs/play/data-safety.md').readAsStringSync(),
      isNot(contains('on every post and profile')),
    );
  });

  test('no legal text describes what the slice does not do', () {
    for (final name in _texts) {
      for (final lang in _languages) {
        final text = _doc('$name.$lang.md').toLowerCase();
        for (final banned in [
          'streak with friends',
          'share your streak',
          'friends post',
          'friend request',
          'freundschaftsanfrage',
          'freunde-beitr',
          'posts for friends',
        ]) {
          expect(text, isNot(contains(banned)), reason: '$name.$lang: $banned');
        }
      }
    }
  });

  test('the legal texts are marked as a draft until the operator approves', () {
    for (final name in _texts) {
      for (final lang in _languages) {
        expect(
          _doc('$name.$lang.md'),
          contains('<!-- DRAFT'),
          reason: '$name.$lang',
        );
      }
    }
  });

  test('the root PRIVACY.md is a copy of the English privacy policy', () {
    expect(File('PRIVACY.md').readAsStringSync(), _doc('privacy.en.md'));
  });

  test('the German legal texts keep one formal register', () {
    final informal = RegExp(r'\b(du|dir|dich|dein(e[nmrs]?)?|kannst|bist)\b');
    for (final name in _texts) {
      expect(informal.hasMatch(_doc('$name.de.md')), isFalse, reason: name);
    }
  });
}
