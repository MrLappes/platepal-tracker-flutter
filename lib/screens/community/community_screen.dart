import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

import '../../components/community/post_card.dart';
import '../../components/community/tester_card.dart';
import '../../models/showcase_post.dart';
import '../../services/account/platepal_account_service.dart';
import '../../services/community/community_settings.dart';
import '../../services/community/community_store.dart';
import '../../services/community/showcase_api.dart';
import '../../services/community/social_api.dart';
import '../../utils/legal_links.dart';
import 'community_intro_screen.dart';
import 'post_actions.dart';
import 'post_detail_screen.dart';

/// `/community`: the intro while the community is off, else the screen.
class CommunityGate extends StatelessWidget {
  const CommunityGate({super.key, this.settings = const CommunitySettings()});

  final CommunitySettings settings;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: settings.enabled(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data!
            ? CommunityScreen(settings: settings)
            : CommunityIntroScreen(settings: settings);
      },
    );
  }
}

/// The community in this slice: the Discover list only. 24 posts a page, a
/// "Load more" button, pull to refresh, and the first page cached for offline.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({
    super.key,
    this.api,
    this.social,
    this.store,
    this.settings = const CommunitySettings(),
    this.opener = openInBrowser,
    this.sharer = shareText,
    this.onOpenPost,
    this.onAddPost,
    this.onPostAction,
  });

  final ShowcaseApi? api;

  /// Asked for the preview state (`/social/me`) before the feed is read.
  final SocialApi? social;
  final CommunityStore? store;
  final CommunitySettings settings;
  final CommunityUrlOpener opener;
  final CommunityTextSharer sharer;

  /// Open a post's page, add it to the dishes, or eat it together / report it.
  /// Without a callback the screen does it itself: the post page, the import
  /// into the dish form, PlatePal, the report sheet.
  final ValueChanged<ShowcasePost>? onOpenPost;
  final ValueChanged<ShowcasePost>? onAddPost;
  final void Function(ShowcasePost post, PostMenuAction action)? onPostAction;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  late final ShowcaseApi _api = widget.api ?? ShowcaseApi();
  late final CommunityStore _store = widget.store ?? CommunityStore();

  List<ShowcasePost> _posts = const [];
  Set<String> _blocked = const {};
  String? _nextCursor;
  bool _loading = true;
  bool _loadingMore = false;
  bool _offline = false;
  bool _failed = false;
  bool _soon = false;
  bool _testerDismissed = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final dismissed = await widget.settings.testerCardDismissed();
    final blocked = await _store.blockedAuthors();
    var posts = _posts;
    String? cursor;
    var offline = false;
    var failed = false;
    var soon = false;
    // While the server only shows the showcase to admins, /social/me says so
    // and remembers it, so the feed read below carries the account. Signed
    // out or offline: the answer stays the remembered one.
    try {
      if (await PlatePalAccountService().storedEmail() != null) {
        await (widget.social ?? SocialApi(settings: widget.settings)).me();
      }
    } on Object {
      // Best effort only.
    }
    try {
      if (!await widget.settings.canViewShowcase()) {
        soon = true;
        throw const CommunityDisabledException();
      }
      final page = await _api.feed();
      posts = page.posts;
      cursor = page.nextCursor;
      await _store.cacheFeed(page.posts);
    } on CommunityDisabledException {
      posts = const [];
    } on ShowcaseException catch (error) {
      if (error.code == 'platepal_showcase_off') {
        // Not open yet: nothing went wrong, so nothing looks like an error.
        soon = true;
        posts = const [];
      } else {
        offline = true;
        posts = await _store.cachedFeed();
        failed = posts.isEmpty;
      }
    } on Object {
      offline = true;
      failed = true;
      posts = await _store.cachedFeed();
      failed = posts.isEmpty;
    }
    if (!mounted) return;
    setState(() {
      _posts = posts;
      _blocked = blocked;
      _nextCursor = cursor;
      _offline = offline;
      _failed = failed;
      _soon = soon;
      _testerDismissed = dismissed;
      _loading = false;
    });
  }

  Future<void> _loadMore() async {
    final cursor = _nextCursor;
    if (cursor == null || _loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _api.feed(cursor: cursor);
      if (!mounted) return;
      setState(() {
        _posts = [..._posts, ...page.posts];
        _nextCursor = page.nextCursor;
      });
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).communityLoadFailed),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _dismissTester() async {
    setState(() => _testerDismissed = true);
    await widget.settings.dismissTesterCard();
  }

  Future<void> _block(ShowcasePost post) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await _store.blockAuthor(post.author.publicId, post.author.name);
    if (!mounted) return;
    setState(() => _blocked = {..._blocked, post.author.publicId});
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.communityBlocked(post.author.name)),
        action: SnackBarAction(
          label: l10n.communityUnblock,
          onPressed: () async {
            await _store.unblockAuthor(post.author.publicId);
            if (mounted) {
              setState(
                () => _blocked = {..._blocked}..remove(post.author.publicId),
              );
            }
          },
        ),
      ),
    );
  }

  Future<void> _menu(ShowcasePost post, PostMenuAction action) async {
    switch (action) {
      case PostMenuAction.block:
        await _block(post);
      case PostMenuAction.shareLink:
        await widget.sharer(LegalLinks.showcasePostUrl(post.id));
      case PostMenuAction.eatTogether:
        final custom = widget.onPostAction;
        if (custom != null) return custom(post, action);
        await eatTogether(
          context,
          post,
          opener: (uri) async {
            try {
              return await widget.opener(uri);
            } on Object {
              return false;
            }
          },
        );
      case PostMenuAction.report:
        final custom = widget.onPostAction;
        if (custom != null) return custom(post, action);
        await reportPost(context, post, api: _api);
    }
  }

  void _open(ShowcasePost post) {
    final custom = widget.onOpenPost;
    if (custom != null) return custom(post);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => PostDetailScreen(
              postId: post.id,
              preloaded: post,
              api: _api,
              store: _store,
              settings: widget.settings,
              sharer: widget.sharer,
            ),
      ),
    );
  }

  Future<void> _add(ShowcasePost post) async {
    final custom = widget.onAddPost;
    if (custom != null) return custom(post);
    await importPost(context, post, api: _api, store: _store);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visible = [
      for (final post in _posts)
        if (!_blocked.contains(post.author.publicId)) post,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.communityTitle.toUpperCase()} //'),
        actions: [
          TextButton(
            onPressed: () => GoRouter.of(context).push('/community/my-posts'),
            child: Text(l10n.myPostsOpen),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (_offline && visible.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Tilli(
                      pose: TilliPose.offline,
                      size: 32,
                      animate: false,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l10n.communityOfflineBanner)),
                  ],
                ),
              ),
            if (!_testerDismissed)
              TesterCard(
                onDismiss: _dismissTester,
                opener: widget.opener,
                sharer: widget.sharer,
              ),
            if (_loading && visible.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_soon)
              const _SoonState()
            else if (visible.isEmpty)
              _EmptyState(failed: _failed, onRetry: _refresh)
            else
              for (final post in visible)
                PostCard(
                  post: post,
                  onOpen: () => _open(post),
                  onAdd: () => _add(post),
                  onMenu: (action) => _menu(post, action),
                ),
            if (_nextCursor != null && !_offline)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: OutlinedButton(
                    onPressed: _loadingMore ? null : _loadMore,
                    child: Text(l10n.communityLoadMore),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The showcase is not open to this account yet: a calm note, no error look.
class _SoonState extends StatelessWidget {
  const _SoonState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Tilli(pose: TilliPose.fork, size: 120, animate: false),
          const SizedBox(height: 16),
          Text(
            l10n.communitySoonTitle,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.communitySoonText,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Tilli(
            pose: failed ? TilliPose.oops : TilliPose.fork,
            size: 120,
            animate: false,
          ),
          const SizedBox(height: 16),
          Text(
            failed ? l10n.communityLoadFailed : l10n.communityEmptyTitle,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (!failed) ...[
            const SizedBox(height: 8),
            Text(
              l10n.communityEmptyText,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ] else ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(l10n.communityRetry),
            ),
          ],
        ],
      ),
    );
  }
}
