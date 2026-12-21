import 'dart:convert';
import 'dart:io';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:platepal_tracker/components/chat/chat_welcome.dart';
import 'package:platepal_tracker/components/chat/message_bubble.dart';
import 'package:platepal_tracker/components/chat/user_avatar.dart';
import 'package:platepal_tracker/components/chat/user_profile_customization_dialog.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/chat_buddy.dart';
import 'package:platepal_tracker/models/chat_message.dart';
import 'package:platepal_tracker/models/chat_profile.dart';
import 'package:platepal_tracker/themes/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(
  Widget child, {
  AppTheme theme = AppThemes.light,
  String locale = 'en',
}) {
  return MaterialApp(
    theme: theme.materialTheme,
    locale: Locale(locale),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

String _assetOf(WidgetTester tester, Finder within) {
  final svg = tester.widget<SvgPicture>(
    find.descendant(of: within, matching: find.byType(SvgPicture)).first,
  );
  return (svg.bytesLoader as SvgAssetLoader).assetName;
}

ChatUserProfile _user({String name = 'Mika', String? avatar}) =>
    ChatUserProfile(
      userId: '1',
      username: name,
      avatarUrl: avatar,
      lastUpdated: DateTime(2026, 12, 1),
    );

ChatMessage _userMessage() => ChatMessage(
  id: 'u',
  content: 'Hello',
  sender: MessageSender.user,
  timestamp: DateTime(2026, 12, 1, 9, 30),
);

void main() {
  test('there are ten buddies, each with light and dark artwork', () {
    expect(ChatBuddy.values.length, 10);
    for (final buddy in ChatBuddy.values) {
      expect(File(buddy.lightPath).existsSync(), isTrue, reason: buddy.name);
      expect(File(buddy.darkPath).existsSync(), isTrue, reason: buddy.name);
      expect(ChatBuddy.fromAvatarValue(buddy.avatarValue), buddy);
    }
  });

  test('stored avatar values resolve to a buddy, the fallback or a picture', () {
    expect(ChatBuddy.fromAvatarValue(null), ChatBuddy.fallback);
    expect(ChatBuddy.fromAvatarValue(''), ChatBuddy.fallback);
    expect(ChatBuddy.fromAvatarValue('buddy:retired'), ChatBuddy.fallback);
    expect(ChatBuddy.fromAvatarValue('buddy:lemon'), ChatBuddy.lemon);
    expect(ChatBuddy.fromAvatarValue('/pictures/me.png'), isNull);
    expect(ChatBuddy.fromAvatarValue('https://example.org/me.png'), isNull);
  });

  test('every buddy has a name in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final names = ChatBuddy.values.map((b) => chatBuddyLabel(l10n, b));
      expect(names.toSet().length, 10, reason: locale.languageCode);
      expect(names.every((n) => n.isNotEmpty), isTrue);
    }
  });

  test('a picked picture is copied into app storage', () async {
    final directory = await Directory.systemTemp.createTemp('chat-avatar-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File(path.join(directory.path, 'picked.JPG'));
    await source.writeAsBytes([1, 2, 3]);
    final documents = Directory(path.join(directory.path, 'documents'));

    final first = await persistChatAvatar(source, documentsDirectory: documents);
    final second = await persistChatAvatar(
      source,
      documentsDirectory: documents,
    );

    expect(first, startsWith(path.join(documents.path, 'chat_avatars')));
    expect(path.extension(first), '.jpg');
    expect(first, isNot(second));
    expect(await File(first).readAsBytes(), [1, 2, 3]);
    expect(await source.exists(), isTrue);
  });

  testWidgets('the avatar shows the chosen buddy for the theme', (
    tester,
  ) async {
    for (final theme in [AppThemes.light, AppThemes.dark]) {
      await tester.pumpWidget(
        _app(const UserAvatar(avatarValue: 'buddy:toast'), theme: theme),
      );
      await tester.pumpAndSettle();
      expect(
        _assetOf(tester, find.byType(UserAvatar)),
        theme.isDark ? ChatBuddy.toast.darkPath : ChatBuddy.toast.lightPath,
      );
    }
    await tester.pumpWidget(_app(const UserAvatar()));
    await tester.pumpAndSettle();
    expect(
      _assetOf(tester, find.byType(UserAvatar)),
      ChatBuddy.fallback.lightPath,
    );
  });

  testWidgets('an own picture replaces the buddy', (tester) async {
    final picture = File('assets/icons/icon.png').absolute.path;
    await tester.pumpWidget(_app(UserAvatar(avatarValue: picture)));
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as FileImage).file.path, picture);
    expect(find.byType(SvgPicture), findsNothing);
  });

  testWidgets('user messages carry the avatar; tapping it opens the profile', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      _app(
        MessageBubble(
          message: _userMessage(),
          userProfile: _user(avatar: 'buddy:carrot'),
          onUserAvatarTap: () => taps++,
        ),
        locale: 'de',
      ),
    );
    expect(
      _assetOf(tester, find.byType(UserAvatar)),
      ChatBuddy.carrot.lightPath,
    );
    final button = find.bySemanticsLabel('Benutzerprofil bearbeiten');
    expect(button, findsOneWidget);
    expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    expect(
      tester.getSemantics(button),
      matchesSemantics(
        label: 'Benutzerprofil bearbeiten',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(button);
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('without a tap handler the avatar is plain decoration', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(MessageBubble(message: _userMessage(), userProfile: _user())),
    );
    expect(find.byType(UserAvatar), findsOneWidget);
    expect(find.bySemanticsLabel('Edit User Profile'), findsNothing);
    handle.dispose();
  });

  testWidgets('the profile dialog offers ten buddies and saves the choice', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final handle = tester.ensureSemantics();
    ChatUserProfile? saved;
    await tester.pumpWidget(
      _app(
        UserProfileCustomizationDialog(
          initialProfile: _user(),
          onProfileUpdated: (profile) => saved = profile,
        ),
        locale: 'de',
      ),
    );
    for (final name in [
      'Avocado', 'Erdbeere', 'Zitrone', 'Karotte', 'Blaubeere',
      'Toast', 'Ei', 'Onigiri', 'Brokkoli', 'Pilz',
    ]) {
      final option = find.bySemanticsLabel(name);
      // The preview above the grid names the selected buddy as well.
      expect(option, findsAtLeastNWidgets(1), reason: name);
      expect(tester.getSize(option.last).height, greaterThanOrEqualTo(48));
    }
    expect(find.text('Eigenes Bild hochladen'), findsOneWidget);
    expect(find.text('Dein Bild bleibt auf diesem Gerät.'), findsOneWidget);
    // Nothing stored yet: the fallback buddy is the selected one.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Avocado').last),
      matchesSemantics(
        label: 'Avocado',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );

    await tester.tap(find.bySemanticsLabel('Zitrone'));
    await tester.pump();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(saved?.avatarUrl, 'buddy:lemon');
    expect(saved?.username, 'Mika');
    final prefs = await SharedPreferences.getInstance();
    final stored =
        jsonDecode(prefs.getString('chat_user_profile')!)
            as Map<String, dynamic>;
    expect(stored['avatarUrl'], 'buddy:lemon');
    handle.dispose();
  });

  testWidgets('picking a buddy replaces a stored own picture', (tester) async {
    SharedPreferences.setMockInitialValues({});
    ChatUserProfile? saved;
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        UserProfileCustomizationDialog(
          initialProfile: _user(avatar: '/pictures/me.png'),
          onProfileUpdated: (profile) => saved = profile,
        ),
      ),
    );
    expect(find.bySemanticsLabel('Your own picture'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Mushroom'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved?.avatarUrl, 'buddy:mushroom');
    handle.dispose();
  });

  testWidgets('the welcome greets by name, as an AI, in the persona tone', (
    tester,
  ) async {
    ChatBotProfile bot(String name, BotPersonalityType persona) =>
        ChatBotProfile(
          botId: 'platepal_assistant',
          name: name,
          personalityType: persona.value,
          behaviorType: 'helpful_expert',
          lastUpdated: DateTime(2026, 12, 1),
        );
    await tester.pumpWidget(
      _app(ChatWelcome(onActionTap: (_) {}), locale: 'de'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hey, ich bin Tilli'), findsOneWidget);
    expect(find.textContaining('KI-Ernährungsassistent'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        ChatWelcome(
          onActionTap: (_) {},
          botProfile: bot('Greg', BotPersonalityType.angryGreg),
        ),
        locale: 'de',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hey, ich bin Greg'), findsOneWidget);
    expect(find.textContaining('keine Ausreden'), findsOneWidget);
  });

  test('every welcome subtitle says it is an AI', () {
    const marker = {'en': 'AI', 'de': 'KI', 'es': 'IA'};
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final subtitle in [
        l10n.componentsChatChatWelcomeChatWelcomeSubtitle,
        l10n.componentsChatChatWelcomeSubtitleNutritionist,
        l10n.componentsChatChatWelcomeSubtitleCasualGymbro,
        l10n.componentsChatChatWelcomeSubtitleAngryGreg,
        l10n.componentsChatChatWelcomeSubtitleVeryAngryBro,
        l10n.componentsChatChatWelcomeSubtitleFitnessCoach,
      ]) {
        expect(subtitle, contains(marker[locale.languageCode]!));
      }
    }
  });
}
