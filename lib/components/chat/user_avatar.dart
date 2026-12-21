import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../../models/chat_buddy.dart';
import 'bot_avatar.dart';

/// Copies a picked picture into app documents so it outlives picker temp
/// files. It stays on the device.
Future<String> persistChatAvatar(
  File source, {
  required Directory documentsDirectory,
}) async {
  final directory = Directory(
    path.join(documentsDirectory.path, 'chat_avatars'),
  );
  await directory.create(recursive: true);
  final extension = path.extension(source.path).toLowerCase();
  final destination = File(
    path.join(directory.path, '${const Uuid().v4()}$extension'),
  );
  await source.copy(destination.path);
  return destination.path;
}

/// Localized name of a buddy, for screen readers and tooltips.
String chatBuddyLabel(AppLocalizations l10n, ChatBuddy buddy) =>
    switch (buddy) {
      ChatBuddy.avocado => l10n.componentsChatUserAvatarBuddyAvocado,
      ChatBuddy.strawberry => l10n.componentsChatUserAvatarBuddyStrawberry,
      ChatBuddy.lemon => l10n.componentsChatUserAvatarBuddyLemon,
      ChatBuddy.carrot => l10n.componentsChatUserAvatarBuddyCarrot,
      ChatBuddy.blueberry => l10n.componentsChatUserAvatarBuddyBlueberry,
      ChatBuddy.toast => l10n.componentsChatUserAvatarBuddyToast,
      ChatBuddy.egg => l10n.componentsChatUserAvatarBuddyEgg,
      ChatBuddy.onigiri => l10n.componentsChatUserAvatarBuddyOnigiri,
      ChatBuddy.broccoli => l10n.componentsChatUserAvatarBuddyBroccoli,
      ChatBuddy.mushroom => l10n.componentsChatUserAvatarBuddyMushroom,
    };

/// The user's avatar: their own picture, the buddy they picked, or the
/// fallback buddy. Decorative; callers label it where it can be tapped.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.avatarValue, this.size = 40});

  /// A file path, a URL, a `buddy:` value or null.
  final String? avatarValue;
  final double size;

  static bool _isLocal(String url) =>
      url.startsWith('/') || url.contains('\\') || url.startsWith('file://');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget buddyArt(ChatBuddy buddy) => Padding(
      padding: EdgeInsets.all(size * 0.06),
      child: SvgPicture.asset(
        buddy.pathFor(theme.brightness),
        width: size * 0.88,
        height: size * 0.88,
        excludeFromSemantics: true,
      ),
    );
    final buddy = ChatBuddy.fromAvatarValue(avatarValue);
    final fallback = buddyArt(ChatBuddy.fallback);
    final Widget child;
    if (buddy != null) {
      child = buddyArt(buddy);
    } else if (_isLocal(avatarValue!)) {
      final url = avatarValue!;
      child = Image.file(
        File(url.startsWith('file://') ? Uri.parse(url).toFilePath() : url),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else {
      child = CachedNetworkImage(
        imageUrl: avatarValue!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      );
    }
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Material(
          color: theme.colorScheme.surface,
          shape: chatAvatarShape(theme, size: size),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  }
}
