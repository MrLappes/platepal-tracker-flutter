import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/models/chat_profile.dart';
import 'package:platepal_tracker/services/storage/chat_profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _storedBot(String name, {String? avatarUrl}) => {
  'botId': 'platepal_assistant',
  'name': name,
  'avatarUrl': avatarUrl,
  'personalityType': 'angryGreg',
  'behaviorType': 'helpful_expert',
  'additionalConfig': null,
  'lastUpdated': '2026-12-01T10:00:00.000',
};

void main() {
  test('the default assistant is called Tilli', () {
    expect(ChatBotProfile.defaultName, 'Tilli');
    expect(ChatBotProfile.createDefault().name, 'Tilli');
    expect(ChatProfiles.createDefault().botProfile.name, 'Tilli');
    expect(
      ChatProfiles.createDefault().botProfile.personalityType,
      BotPersonalityType.nice.value,
    );
  });

  test('the assistant label is Tilli in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      expect(
        lookupAppLocalizations(locale).componentsChatMessageBubbleAssistant,
        'Tilli',
        reason: locale.languageCode,
      );
    }
    expect(AppLocalizations.supportedLocales, contains(const Locale('de')));
  });

  test('a stored old default name follows the default to Tilli', () {
    final profile = ChatBotProfile.fromJson(_storedBot('PlatePal Assistant'));
    expect(profile.name, 'Tilli');
    expect(profile.personalityType, 'angryGreg');
  });

  test('a name the user chose is kept', () {
    for (final name in ['Greg', 'PlatePal assistant', 'My PlatePal Assistant']) {
      expect(ChatBotProfile.fromJson(_storedBot(name)).name, name);
    }
  });

  test('nothing stored loads the Tilli default', () async {
    SharedPreferences.setMockInitialValues({});
    final profile = await ChatProfileService.loadBotProfile();
    expect(profile.name, 'Tilli');
    expect(profile.avatarUrl, isNull);
  });

  test('loading keeps a custom name and avatar, and renames the old default', () async {
    SharedPreferences.setMockInitialValues({
      'chat_bot_profile': jsonEncode(
        _storedBot('Coach Kim', avatarUrl: '/pictures/kim.png'),
      ),
    });
    final custom = await ChatProfileService.loadBotProfile();
    expect(custom.name, 'Coach Kim');
    expect(custom.avatarUrl, '/pictures/kim.png');

    SharedPreferences.setMockInitialValues({
      'chat_bot_profile': jsonEncode(_storedBot('PlatePal Assistant')),
    });
    final legacy = await ChatProfileService.loadBotProfile();
    expect(legacy.name, 'Tilli');
    expect(legacy.personalityType, 'angryGreg');
  });

  test('a saved profile round-trips its name', () async {
    SharedPreferences.setMockInitialValues({});
    final saved = ChatBotProfile.createDefault().copyWith(name: 'Greg');
    expect(await ChatProfileService.saveBotProfile(saved), isTrue);
    expect((await ChatProfileService.loadBotProfile()).name, 'Greg');
  });
}
