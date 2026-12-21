import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

import '../../models/chat_profile.dart';

/// The Tilli pose that stands in for a bot persona without a custom avatar.
extension BotPersonalityTilli on BotPersonalityType {
  TilliPose get tilliPose => switch (this) {
    BotPersonalityType.nutritionist => TilliPose.expert,
    BotPersonalityType.casualGymbro => TilliPose.lift,
    BotPersonalityType.angryGreg => TilliPose.shaker,
    BotPersonalityType.veryAngryBro => TilliPose.rage,
    BotPersonalityType.fitnessCoach => TilliPose.move,
    BotPersonalityType.nice => TilliPose.wave,
  };
}

/// Default pose for a stored personality value; unknown values fall back to
/// the friendly persona, like [BotPersonalityType.fromString].
TilliPose tilliPoseForPersonality(String? personalityType) =>
    BotPersonalityType.fromString(personalityType ?? '').tilliPose;

/// Cut-corner tile shared by the chat avatars.
ShapeBorder chatAvatarShape(ThemeData theme, {required double size}) =>
    BeveledRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(size * 0.16)),
      side: BorderSide(color: theme.dividerColor),
    );

/// The assistant's avatar: the picture the user chose, else the Tilli pose of
/// the persona. Decorative; the name next to it says who is speaking.
class BotAvatar extends StatelessWidget {
  const BotAvatar({
    super.key,
    required this.personalityType,
    this.avatarUrl,
    this.size = 40,
  });

  BotAvatar.forProfile(ChatBotProfile? profile, {super.key, this.size = 40})
    : personalityType = profile?.personalityType,
      avatarUrl = profile?.avatarUrl;

  final String? personalityType;
  final String? avatarUrl;
  final double size;

  static bool _isLocal(String url) =>
      url.startsWith('/') || url.contains('\\') || url.startsWith('file://');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final url = avatarUrl;
    final hasCustom = url != null && url.isNotEmpty;
    // The pose keeps its whole silhouette; the mat behind it is the surface
    // the light or die-cut dark artwork was drawn for.
    final tilli = Padding(
      padding: EdgeInsets.all(size * 0.04),
      child: Tilli(
        pose: tilliPoseForPersonality(personalityType),
        size: size * 0.92,
        animate: false,
      ),
    );
    final Widget child;
    if (!hasCustom) {
      child = tilli;
    } else if (_isLocal(url)) {
      child = Image.file(
        File(url.startsWith('file://') ? Uri.parse(url).toFilePath() : url),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => tilli,
      );
    } else {
      child = CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) => tilli,
        errorWidget: (_, _, _) => tilli,
      );
    }
    final shape = chatAvatarShape(theme, size: size);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Material(
          color: theme.colorScheme.surface,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  }
}
