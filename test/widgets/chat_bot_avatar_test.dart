import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/chat/bot_avatar.dart';
import 'package:platepal_tracker/components/chat/bot_profile_customization_dialog.dart';
import 'package:platepal_tracker/components/chat/chat_header.dart';
import 'package:platepal_tracker/components/chat/message_bubble.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/chat_message.dart';
import 'package:platepal_tracker/models/chat_profile.dart';
import 'package:platepal_tracker/themes/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

Widget _app(Widget child, {AppTheme theme = AppThemes.light, String locale = 'en'}) {
  return MaterialApp(
    theme: theme.materialTheme,
    locale: Locale(locale),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

String _shownAsset(WidgetTester tester) {
  final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
  return (svg.bytesLoader as SvgAssetLoader).assetName;
}

ChatBotProfile _bot({
  String name = 'Tilli',
  BotPersonalityType persona = BotPersonalityType.nice,
  String? avatarUrl,
}) => ChatBotProfile(
  botId: 'platepal_assistant',
  name: name,
  avatarUrl: avatarUrl,
  personalityType: persona.value,
  behaviorType: 'helpful_expert',
  lastUpdated: DateTime(2026, 12, 1),
);

ChatMessage _message(MessageSender sender) => ChatMessage(
  id: sender.name,
  content: 'Hello',
  sender: sender,
  timestamp: DateTime(2026, 12, 1, 9, 30),
);

void main() {
  const expected = <BotPersonalityType, TilliPose>{
    BotPersonalityType.nutritionist: TilliPose.expert,
    BotPersonalityType.casualGymbro: TilliPose.lift,
    BotPersonalityType.angryGreg: TilliPose.shaker,
    BotPersonalityType.veryAngryBro: TilliPose.rage,
    BotPersonalityType.fitnessCoach: TilliPose.move,
    BotPersonalityType.nice: TilliPose.wave,
  };

  test('every persona has its own Tilli with light and dark artwork', () {
    expect(expected.keys.toSet(), BotPersonalityType.values.toSet());
    for (final persona in BotPersonalityType.values) {
      final pose = persona.tilliPose;
      expect(pose, expected[persona], reason: persona.value);
      expect(tilliPoseForPersonality(persona.value), pose);
      expect(File(pose.lightPath).existsSync(), isTrue, reason: pose.lightPath);
      expect(File(pose.darkPath).existsSync(), isTrue, reason: pose.darkPath);
    }
    expect(
      BotPersonalityType.values.map((p) => p.tilliPose).toSet().length,
      BotPersonalityType.values.length,
    );
  });

  test('an unknown or missing persona falls back to the friendly Tilli', () {
    expect(tilliPoseForPersonality(null), TilliPose.wave);
    expect(tilliPoseForPersonality('retired_persona'), TilliPose.wave);
  });

  testWidgets('the default avatar is the persona pose for the theme', (
    tester,
  ) async {
    for (final theme in [AppThemes.light, AppThemes.dark]) {
      for (final persona in BotPersonalityType.values) {
        await tester.pumpWidget(
          _app(BotAvatar(personalityType: persona.value), theme: theme),
        );
        await tester.pumpAndSettle();
        expect(
          _shownAsset(tester),
          persona.tilliPose.pathFor(
            theme.isDark ? Brightness.dark : Brightness.light,
          ),
          reason: '${persona.value} ${theme.name}',
        );
      }
    }
  });

  testWidgets('a picture the user chose replaces the persona pose', (
    tester,
  ) async {
    final picture = File('assets/icons/icon.png').absolute.path;
    await tester.pumpWidget(
      _app(
        BotAvatar.forProfile(
          _bot(persona: BotPersonalityType.angryGreg, avatarUrl: picture),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as FileImage).file.path, picture);
    expect(find.byType(SvgPicture), findsNothing);

    await tester.pumpWidget(
      _app(
        const BotAvatar(
          personalityType: 'angryGreg',
          avatarUrl: 'https://example.invalid/greg.png',
        ),
      ),
    );
    expect(find.byType(CachedNetworkImage), findsOneWidget);
  });

  testWidgets('the avatar is decorative for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const BotAvatar(personalityType: 'nice')));
    expect(
      tester.getSemantics(find.byType(BotAvatar)).label,
      isEmpty,
    );
    handle.dispose();
  });

  testWidgets('the header shows name, persona and its Tilli', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        ChatHeader(
          botProfile: _bot(persona: BotPersonalityType.angryGreg),
          onBotProfileUpdated: (_) {},
        ),
        locale: 'de',
      ),
    );
    expect(find.text('Tilli'), findsOneWidget);
    expect(find.text('INTENSIV & SUPPLEMENT-FOKUSSIERT'), findsOneWidget);
    // Screen readers get the description as written, not the upper-case look.
    expect(
      find.bySemanticsLabel(RegExp('Intensiv & Supplement-fokussiert')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('INTENSIV')), findsNothing);
    expect(_shownAsset(tester), TilliPose.shaker.lightPath);
    final edit = find.byType(IconButton);
    expect(tester.getSize(edit).height, greaterThanOrEqualTo(48));
    handle.dispose();
  });

  testWidgets('assistant bubbles carry the name, bot tag and persona Tilli', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        MessageBubble(
          message: _message(MessageSender.assistant),
          botProfile: _bot(persona: BotPersonalityType.veryAngryBro),
        ),
        theme: AppThemes.dark,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tilli'), findsOneWidget);
    expect(find.text('BOT'), findsOneWidget);
    expect(_shownAsset(tester), TilliPose.rage.darkPath);
    expect(
      find.text('AI-generated · may be inaccurate · not medical advice'),
      findsOneWidget,
    );
    expect(find.byTooltip('Report this answer'), findsOneWidget);
  });

  testWidgets('an assistant bubble without a profile is Tilli', (tester) async {
    await tester.pumpWidget(
      _app(MessageBubble(message: _message(MessageSender.assistant))),
    );
    expect(find.text('Tilli'), findsOneWidget);
    expect(_shownAsset(tester), TilliPose.wave.lightPath);
  });

  testWidgets('a custom assistant name is shown as typed', (tester) async {
    await tester.pumpWidget(
      _app(
        MessageBubble(
          message: _message(MessageSender.assistant),
          botProfile: _bot(name: 'Coach Kim'),
        ),
      ),
    );
    expect(find.text('Coach Kim'), findsOneWidget);
    expect(find.text('Tilli'), findsNothing);
  });

  testWidgets('the stored default user name is shown in the app language', (
    tester,
  ) async {
    ChatUserProfile user(String name) => ChatUserProfile(
      userId: '1',
      username: name,
      lastUpdated: DateTime(2026, 12, 1),
    );
    await tester.pumpWidget(
      _app(
        MessageBubble(
          message: _message(MessageSender.user),
          userProfile: user(ChatUserProfile.defaultUsername),
        ),
        locale: 'de',
      ),
    );
    expect(find.text('Du'), findsOneWidget);
    expect(find.text('You'), findsNothing);
    expect(find.byType(BotAvatar), findsNothing);

    await tester.pumpWidget(
      _app(
        MessageBubble(
          message: _message(MessageSender.user),
          userProfile: user('Mika'),
        ),
        locale: 'de',
      ),
    );
    expect(find.text('Mika'), findsOneWidget);
  });

  testWidgets('agent details open from a full-size button', (tester) async {
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: MessageBubble(
            message: ChatMessage(
              id: 'agent',
              content: 'Done',
              sender: MessageSender.assistant,
              timestamp: DateTime(2026, 12, 1),
              metadata: const {
                'mode': 'full_agent_pipeline',
                'stepResults': <Object>[],
              },
            ),
          ),
        ),
        locale: 'de',
      ),
    );
    final details = find.widgetWithText(OutlinedButton, 'Agent-Details anzeigen');
    expect(details, findsOneWidget);
    expect(tester.getSize(details).height, greaterThanOrEqualTo(48));
    await tester.tap(details);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('bubbles survive large text on a narrow screen', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 900),
          textScaler: TextScaler.linear(2),
        ),
        child: _app(
          ListView(
            children: [
              MessageBubble(
                message: _message(MessageSender.assistant),
                botProfile: _bot(name: 'A rather long assistant name'),
              ),
              MessageBubble(message: _message(MessageSender.user)),
            ],
          ),
          locale: 'de',
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('removing the picture brings the persona Tilli back', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    ChatBotProfile? saved;
    await tester.pumpWidget(
      _app(
        BotProfileCustomizationDialog(
          initialProfile: _bot(avatarUrl: '/pictures/bot.png'),
          onProfileUpdated: (profile) => saved = profile,
        ),
      ),
    );
    await tester.tap(find.text('Remove Avatar'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved, isNotNull);
    expect(saved!.avatarUrl, isNull);
    expect(saved!.name, 'Tilli');
  });

  testWidgets('the profile dialog previews the Tilli of the chosen persona', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        BotProfileCustomizationDialog(
          initialProfile: _bot(),
          onProfileUpdated: (_) {},
        ),
      ),
    );
    expect(_shownAsset(tester), TilliPose.wave.lightPath);
    await tester.tap(find.text('Nice & Friendly'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Angry Greg').last);
    await tester.pumpAndSettle();
    expect(_shownAsset(tester), TilliPose.shaker.lightPath);
  });
}
