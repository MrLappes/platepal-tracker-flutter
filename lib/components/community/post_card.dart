import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

import '../../models/showcase_post.dart';

/// What the three-dot menu of a card can do.
enum PostMenuAction { eatTogether, shareLink, report, block }

/// One post of the Discover feed. Report and block are separate entries.
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onOpen,
    required this.onAdd,
    required this.onMenu,
    this.now,
    this.imageOverride,
    this.preview = false,
  });

  final ShowcasePost post;
  final VoidCallback onOpen;
  final VoidCallback onAdd;
  final ValueChanged<PostMenuAction> onMenu;

  /// The clock for "2 h ago"; tests pass a fixed one.
  final DateTime? now;

  /// A photo that is not uploaded yet (the share preview); drawn instead of
  /// [ShowcasePost.image].
  final ImageProvider? imageOverride;

  /// The share preview: no add button and no menu.
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onOpen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: _CardImage(image: post.image, localImage: imageOverride),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.title,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _Avatar(name: post.author.name),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '@${post.author.name} · '
                              '${_age(l10n, post.publishedAt, now ?? DateTime.now())}'
                              ' · ${_origin(l10n, post.origin)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _nutritionLine(l10n, post),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (preview)
            const SizedBox(height: 12)
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton.icon(
                        onPressed: onAdd,
                        icon: const Icon(AppIcons.add),
                        label: Text(l10n.communityAddToDishes),
                      ),
                    ),
                  ),
                  PopupMenuButton<PostMenuAction>(
                    tooltip: l10n.communityPostMenuTooltip,
                    icon: const Icon(AppIcons.moreVert),
                    onSelected: onMenu,
                    itemBuilder:
                        (context) => [
                          PopupMenuItem(
                            value: PostMenuAction.eatTogether,
                            child: Text(l10n.communityMenuEatTogether),
                          ),
                          PopupMenuItem(
                            value: PostMenuAction.shareLink,
                            child: Text(l10n.communityMenuShareLink),
                          ),
                          PopupMenuItem(
                            value: PostMenuAction.report,
                            child: Text(l10n.communityMenuReport),
                          ),
                          PopupMenuItem(
                            value: PostMenuAction.block,
                            child: Text(
                              l10n.communityMenuBlock(post.author.name),
                            ),
                          ),
                        ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String _origin(AppLocalizations l10n, String origin) =>
      origin == 'platepal'
          ? l10n.communityFromPlatePal
          : l10n.communityFromTracker;

  static String _age(AppLocalizations l10n, DateTime at, DateTime now) {
    final diff = now.difference(at);
    if (diff.inMinutes < 1) return l10n.communityAgoNow;
    if (diff.inHours < 1) return l10n.communityAgoMinutes(diff.inMinutes);
    if (diff.inDays < 1) return l10n.communityAgoHours(diff.inHours);
    return l10n.communityAgoDays(diff.inDays);
  }

  /// Per-serving values of the recipe, or "No amounts yet" when the author
  /// shared none.
  static String _nutritionLine(AppLocalizations l10n, ShowcasePost post) {
    final nutrition = post.nutrition;
    if (nutrition == null) return l10n.communityNoAmounts;
    final servings = post.servings > 0 ? post.servings : 1;
    String value(double total) => (total / servings).round().toString();
    return l10n.communityCardNutrition(
      value(nutrition.calories),
      value(nutrition.protein),
      value(nutrition.carbs),
      value(nutrition.fat),
    );
  }
}

class _CardImage extends StatelessWidget {
  const _CardImage({required this.image, this.localImage});

  final ShowcaseImage? image;
  final ImageProvider? localImage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: _tint(image?.colour) ?? scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          AppIcons.plateHeart,
          size: 48,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
    final local = localImage;
    if (local != null) {
      return Image(image: local, fit: BoxFit.cover);
    }
    final url = image?.card;
    if (url == null) return placeholder;
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => placeholder,
    );
  }

  static Color? _tint(String? hex) {
    if (hex == null) return null;
    final value = int.tryParse(hex.substring(1), radix: 16);
    return value == null ? null : Color(0xFF000000 | value);
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return CircleAvatar(
      radius: 10,
      backgroundColor: scheme.primaryContainer,
      child: Text(
        initial,
        style: TextStyle(fontSize: 11, color: scheme.onPrimaryContainer),
      ),
    );
  }
}
