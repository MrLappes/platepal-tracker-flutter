import 'package:material_ui/material_ui.dart';
import '../../models/chat_profile.dart';
import 'bot_avatar.dart';
import 'bot_profile_customization_dialog.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class ChatHeader extends StatelessWidget {
  final ChatBotProfile botProfile;
  final Function(ChatBotProfile) onBotProfileUpdated;

  const ChatHeader({
    super.key,
    required this.botProfile,
    required this.onBotProfileUpdated,
  });

  void _editBotProfile(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => BotProfileCustomizationDialog(
            initialProfile: botProfile,
            onProfileUpdated: onBotProfileUpdated,
          ),
    );
  }

  String _getPersonalityDescription(
    BuildContext context,
    String personalityType,
  ) {
    final l10n = AppLocalizations.of(context);
    switch (personalityType) {
      case 'nutritionist':
        return l10n.componentsChatBotPersonalityDescriptionNutritionist;
      case 'casualGymbro':
        return l10n.componentsChatBotPersonalityDescriptionCasualGymbro;
      case 'angryGreg':
        return l10n.componentsChatBotPersonalityDescriptionAngryGreg;
      case 'veryAngryBro':
        return l10n.componentsChatBotPersonalityDescriptionVeryAngryBro;
      case 'fitnessCoach':
        return l10n.componentsChatBotPersonalityDescriptionFitnessCoach;
      case 'nice':
      default:
        return l10n.componentsChatBotPersonalityDescriptionNice;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final description = _getPersonalityDescription(
      context,
      botProfile.personalityType,
    );
    // Use Material to match AppBar elevation and color
    return Material(
      elevation: theme.appBarTheme.scrolledUnderElevation ?? 1,
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => _editBotProfile(context),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              BotAvatar.forProfile(botProfile, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      botProfile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Read out as written; only the look is upper case.
                    Semantics(
                      label: description,
                      excludeSemantics: true,
                      child: Text(
                        description.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _editBotProfile(context),
                icon: Icon(
                  AppIcons.edit,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                tooltip:
                    AppLocalizations.of(
                      context,
                    ).componentsChatEditBotProfileTooltip,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
