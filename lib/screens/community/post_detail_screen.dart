import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

import '../../models/showcase_post.dart';
import '../../services/community/community_settings.dart';
import '../../services/community/community_store.dart';
import '../../services/community/showcase_api.dart';
import '../../services/storage/dish_service.dart';
import '../../utils/legal_links.dart';
import '../../utils/number_parsing.dart';
import '../../components/community/tester_card.dart';
import 'post_actions.dart';

/// One post: photo, author, ingredients with amounts, nutrition as the author
/// stated it, and what to do with it (add, log, eat together, report).
///
/// Opened from the feed with [preloaded]; opened from a link ([openedByLink])
/// it loads the post itself, and while the community is off it asks first and
/// sends nothing until the user says "Load".
class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({
    super.key,
    required this.postId,
    this.preloaded,
    this.openedByLink = false,
    this.api,
    this.store,
    this.settings = const CommunitySettings(),
    this.dishService,
    this.opener = openExternally,
    this.sharer = shareText,
    this.imageSaver = savePostImage,
    this.sessionToken,
  });

  final String postId;
  final ShowcasePost? preloaded;
  final bool openedByLink;
  final ShowcaseApi? api;
  final CommunityStore? store;
  final CommunitySettings settings;
  final DishService? dishService;
  final PostUrlOpener opener;
  final CommunityTextSharer sharer;
  final PostImageSaver imageSaver;
  final Future<String?> Function()? sessionToken;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

enum _Phase { checking, askToLoad, loading, ready, gone, notFound, failed }

class _PostDetailScreenState extends State<PostDetailScreen> {
  late final ShowcaseApi _api = widget.api ?? ShowcaseApi();
  late final CommunityStore _store = widget.store ?? CommunityStore();
  late final DishService _dishService = widget.dishService ?? DishService();

  _Phase _phase = _Phase.checking;
  ShowcasePost? _post;

  @override
  void initState() {
    super.initState();
    _start();
  }

  /// Post ids are short URL-safe strings; anything else never reaches the API.
  static final RegExp _validId = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  Future<void> _start() async {
    if (!_validId.hasMatch(widget.postId)) {
      setState(() => _phase = _Phase.notFound);
      return;
    }
    final preloaded = widget.preloaded;
    if (preloaded != null) {
      setState(() {
        _post = preloaded;
        _phase = _Phase.ready;
      });
      return;
    }
    if (widget.openedByLink && !await widget.settings.enabled()) {
      if (mounted) setState(() => _phase = _Phase.askToLoad);
      return;
    }
    await _load();
  }

  Future<void> _load() async {
    setState(() => _phase = _Phase.loading);
    try {
      final post = await _api.post(
        widget.postId,
        userAskedForThisPost: widget.openedByLink,
      );
      if (!mounted) return;
      setState(() {
        _post = post;
        _phase = _Phase.ready;
      });
    } on ShowcaseGoneException {
      if (mounted) setState(() => _phase = _Phase.gone);
    } on ShowcaseException catch (error) {
      if (mounted) {
        setState(
          () => _phase = error.isNotFound ? _Phase.notFound : _Phase.failed,
        );
      }
    } on Object {
      if (mounted) setState(() => _phase = _Phase.failed);
    }
  }

  void _close() {
    if (GoRouter.maybeOf(context) case final router?) {
      router.canPop() ? router.pop() : router.go('/');
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _menu(_Menu action) async {
    final post = _post;
    if (post == null) return;
    switch (action) {
      case _Menu.shareLink:
        await widget.sharer(LegalLinks.showcasePostUrl(post.id));
      case _Menu.report:
        await reportPost(
          context,
          post,
          api: _api,
          sessionToken: widget.sessionToken,
          openedFromLink: widget.openedByLink,
        );
      case _Menu.block:
        final l10n = AppLocalizations.of(context);
        final messenger = ScaffoldMessenger.of(context);
        await _store.blockAuthor(post.author.publicId, post.author.name);
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.communityBlocked(post.author.name))),
        );
        if (mounted) _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final post = _post;
    return Scaffold(
      appBar: AppBar(
        title: Text(post?.title ?? l10n.communityTitle),
        actions: [
          if (post != null)
            PopupMenuButton<_Menu>(
              tooltip: l10n.communityPostMenuTooltip,
              icon: const Icon(AppIcons.moreVert),
              onSelected: _menu,
              itemBuilder:
                  (context) => [
                    PopupMenuItem(
                      value: _Menu.shareLink,
                      child: Text(l10n.communityMenuShareLink),
                    ),
                    PopupMenuItem(
                      value: _Menu.report,
                      child: Text(l10n.communityMenuReport),
                    ),
                    PopupMenuItem(
                      value: _Menu.block,
                      child: Text(l10n.communityMenuBlock(post.author.name)),
                    ),
                  ],
            ),
        ],
      ),
      body: switch (_phase) {
        _Phase.checking ||
        _Phase.loading => const Center(child: CircularProgressIndicator()),
        _Phase.askToLoad => _Message(
          pose: TilliPose.fork,
          title: l10n.communityLinkPromptTitle,
          text: l10n.communityLinkPromptText,
          actions: [
            OutlinedButton(
              onPressed: _close,
              child: Text(l10n.communityLinkCancel),
            ),
            FilledButton(onPressed: _load, child: Text(l10n.communityLinkLoad)),
          ],
        ),
        _Phase.gone => _Message(
          pose: TilliPose.oops,
          title: l10n.communityPostGone,
        ),
        _Phase.notFound => _Message(
          pose: TilliPose.oops,
          title: l10n.communityPostNotFound,
        ),
        _Phase.failed => _Message(
          pose: TilliPose.oops,
          title: l10n.communityLoadFailed,
          actions: [
            OutlinedButton(onPressed: _load, child: Text(l10n.communityRetry)),
          ],
        ),
        _Phase.ready => _PostBody(
          post: post!,
          onAdd:
              () => importPost(
                context,
                post,
                api: _api,
                store: _store,
                dishService: _dishService,
                imageSaver: widget.imageSaver,
              ),
          onLog:
              () => importAndLog(
                context,
                post,
                api: _api,
                store: _store,
                dishService: _dishService,
                imageSaver: widget.imageSaver,
              ),
          onEatTogether:
              () => eatTogether(context, post, opener: widget.opener),
          onTest: () => widget.opener(Uri.parse(LegalLinks.testPlatePalUrl)),
        ),
      },
    );
  }
}

enum _Menu { shareLink, report, block }

class _Message extends StatelessWidget {
  const _Message({
    required this.pose,
    required this.title,
    this.text,
    this.actions = const [],
  });

  final TilliPose pose;
  final String title;
  final String? text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tilli(pose: pose, size: 120, animate: false),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (text != null) ...[
              const SizedBox(height: 8),
              Text(
                text!,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: actions),
            ],
          ],
        ),
      ),
    );
  }
}

class _PostBody extends StatelessWidget {
  const _PostBody({
    required this.post,
    required this.onAdd,
    required this.onLog,
    required this.onEatTogether,
    required this.onTest,
  });

  final ShowcasePost post;
  final VoidCallback onAdd;
  final VoidCallback onLog;
  final VoidCallback onEatTogether;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final nutrition = post.nutrition;
    final servings = post.servings > 0 ? post.servings : 1.0;
    String value(double total, [double divisor = 1]) =>
        formatAmount((total / divisor).round(), locale);
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (post.image != null)
          AspectRatio(
            aspectRatio: 4 / 3,
            child: CachedNetworkImage(
              imageUrl: post.image!.full,
              fit: BoxFit.cover,
              placeholder: (_, _) => const ColoredBox(color: Colors.black12),
              errorWidget:
                  (_, _, _) => ColoredBox(
                    color: scheme.surfaceContainerHighest,
                    child: Icon(
                      AppIcons.plateHeart,
                      size: 48,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(post.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      post.author.name.isEmpty
                          ? '?'
                          : post.author.name.characters.first.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '@${post.author.name} · '
                      '${post.origin == 'platepal' ? l10n.communityFromPlatePal : l10n.communityFromTracker}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              if (post.caption != null && post.caption!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(post.caption!, style: theme.textTheme.bodyLarge),
              ],
              const SizedBox(height: 16),
              Text(
                l10n.communityIngredients,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              for (final ingredient in post.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(child: Text(ingredient.name)),
                      if (ingredient.amount > 0)
                        Text(
                          '${formatAmount(ingredient.amount, locale)} ${ingredient.unit}'
                              .trim(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              if (nutrition == null)
                Text(l10n.communityNoNutritionShared)
              else ...[
                Text(
                  l10n.communityPerServing(
                    value(nutrition.calories, servings),
                    value(nutrition.protein, servings),
                    value(nutrition.carbs, servings),
                    value(nutrition.fat, servings),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.communityWholeRecipe(
                    formatAmount(servings, locale),
                    value(nutrition.calories),
                    value(nutrition.protein),
                    value(nutrition.carbs),
                    value(nutrition.fat),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                l10n.communityValuesNotChecked,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(AppIcons.add),
                label: Text(l10n.communityAddToDishes),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: onLog,
                child: Text(l10n.communityLogNow),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: onEatTogether,
                child: Text(l10n.communityMenuEatTogether),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: onTest,
                  child: Text(l10n.communityTesterTestPlatePal),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
