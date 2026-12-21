import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

import '../../models/chat_profile.dart';
import 'bot_avatar.dart';

class ChatWelcome extends StatelessWidget {
  final Function(String) onActionTap;

  /// The assistant that greets the user. Without one Tilli is shown thinking.
  final ChatBotProfile? botProfile;

  const ChatWelcome({super.key, required this.onActionTap, this.botProfile});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeHeader(context, theme, localizations),
          const SizedBox(height: 28),
          _buildGetStartedSection(context, theme, localizations),
          const SizedBox(height: 12),
          _buildQuickActionOptions(context, theme, localizations),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader(
    BuildContext context,
    ThemeData theme,
    AppLocalizations localizations,
  ) {
    final profile = botProfile;
    return Material(
      color: theme.colorScheme.surface,
      shape: BeveledRectangleBorder(
        borderRadius: const BorderRadius.only(
          bottomRight: Radius.circular(20),
        ),
        side: BorderSide(color: theme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Tilli(
              pose:
                  profile == null
                      ? TilliPose.think
                      : tilliPoseForPersonality(profile.personalityType),
              size: 104,
            ),
            const SizedBox(height: 16),
            Text(
              localizations.componentsChatChatWelcomeChatWelcomeTitle(
                profile?.name ?? ChatBotProfile.defaultName,
              ),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _subtitle(localizations),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Every persona introduces itself in its own tone, always as an AI.
  String _subtitle(AppLocalizations l10n) {
    final persona = BotPersonalityType.fromString(
      botProfile?.personalityType ?? '',
    );
    return switch (persona) {
      BotPersonalityType.nutritionist =>
        l10n.componentsChatChatWelcomeSubtitleNutritionist,
      BotPersonalityType.casualGymbro =>
        l10n.componentsChatChatWelcomeSubtitleCasualGymbro,
      BotPersonalityType.angryGreg =>
        l10n.componentsChatChatWelcomeSubtitleAngryGreg,
      BotPersonalityType.veryAngryBro =>
        l10n.componentsChatChatWelcomeSubtitleVeryAngryBro,
      BotPersonalityType.fitnessCoach =>
        l10n.componentsChatChatWelcomeSubtitleFitnessCoach,
      BotPersonalityType.nice =>
        l10n.componentsChatChatWelcomeChatWelcomeSubtitle,
    };
  }

  Widget _buildGetStartedSection(
    BuildContext context,
    ThemeData theme,
    AppLocalizations localizations,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.componentsChatChatWelcomeGetStartedToday,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          localizations.componentsChatChatWelcomeWhatCanIHelpWith,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionOptions(
    BuildContext context,
    ThemeData theme,
    AppLocalizations localizations,
  ) {
    final quickActions = [
      _QuickActionOption(
        icon: AppIcons.plate,
        title: localizations.componentsChatChatWelcomeSuggestMeal,
        subtitle: localizations.componentsChatChatWelcomeSuggestMealSubtitle,
        message: localizations.componentsChatChatWelcomeSuggestMealMessage,
      ),
      _QuickActionOption(
        icon: AppIcons.chartBars,
        title: localizations.componentsChatChatWelcomeAnalyzeNutrition,
        subtitle:
            localizations.componentsChatChatWelcomeAnalyzeNutritionSubtitle,
        message: localizations.componentsChatChatWelcomeAnalyzeNutritionMessage,
      ),
      _QuickActionOption(
        icon: AppIcons.swap,
        title: localizations.componentsChatChatWelcomeFindAlternatives,
        subtitle:
            localizations.componentsChatChatWelcomeFindAlternativesSubtitle,
        message: localizations.componentsChatChatWelcomeFindAlternativesMessage,
      ),
      _QuickActionOption(
        icon: AppIcons.calculator,
        title: localizations.componentsChatChatWelcomeCalculateMacros,
        subtitle:
            localizations.componentsChatChatWelcomeCalculateMacrosSubtitle,
        message: localizations.componentsChatChatWelcomeCalculateMacrosMessage,
      ),
      _QuickActionOption(
        icon: AppIcons.calendar,
        title: localizations.componentsChatChatWelcomeMealPlan,
        subtitle: localizations.componentsChatChatWelcomeMealPlanSubtitle,
        message: localizations.componentsChatChatWelcomeMealPlanMessage,
      ),
      _QuickActionOption(
        icon: AppIcons.info,
        title: localizations.componentsChatChatWelcomeIngredientInfo,
        subtitle: localizations.componentsChatChatWelcomeIngredientInfoSubtitle,
        message: localizations.componentsChatChatWelcomeIngredientInfoMessage,
      ),
    ];

    return Column(
      children:
          quickActions
              .map((action) => _buildActionCard(context, theme, action))
              .toList(),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    ThemeData theme,
    _QuickActionOption action,
  ) {
    final scheme = theme.colorScheme;
    const shape = BeveledRectangleBorder(
      borderRadius: BorderRadius.only(bottomRight: Radius.circular(12)),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: scheme.surface,
        shape: shape.copyWith(side: BorderSide(color: theme.dividerColor)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onActionTap(action.message),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: ShapeDecoration(
                    color: scheme.primary.withValues(alpha: 0.14),
                    shape: const BeveledRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(6)),
                    ),
                  ),
                  child: Icon(action.icon, color: scheme.onSurface, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        action.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        action.subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  AppIcons.arrowForward,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionOption {
  final IconData icon;
  final String title;
  final String subtitle;
  final String message;

  const _QuickActionOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.message,
  });
}
