import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

import '../../components/community/showcase_messages.dart';
import '../../models/showcase_post.dart';
import '../../services/community/community_settings.dart';
import '../../services/community/community_store.dart';
import '../../services/community/dish_ref.dart';
import '../../services/community/social_api.dart';

/// `/community/my-posts`: the author's own posts in every state, the
/// statement of reasons for a post that was not published or was removed, a
/// way to delete each post, and the switch that turns the community off.
class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({
    super.key,
    this.api,
    this.settings = const CommunitySettings(),
    this.store,
  });

  final SocialApi? api;
  final CommunitySettings settings;
  final CommunityStore? store;

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen> {
  late final SocialApi _api = widget.api ?? SocialApi();
  List<MyPost> _posts = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final posts = await _api.myPosts();
      if (!mounted) return;
      setState(() {
        _posts = posts;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = showcaseErrorMessage(AppLocalizations.of(context), error);
      });
    }
  }

  Future<void> _delete(MyPost post) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(l10n.myPostsDeleteTitle),
            content: Text(l10n.myPostsDeleteText),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.myPostsCancel),
              ),
              FilledButton(
                key: const Key('myPostDeleteConfirm'),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.myPostsDeleteConfirm),
              ),
            ],
          ),
    );
    if (confirmed != true) return;
    try {
      await _api.deletePost(post.id);
      if (!mounted) return;
      setState(
        () =>
            _posts = [
              for (final p in _posts)
                if (p.id != post.id) p,
            ],
      );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.myPostsDeleteFailed)));
    }
  }

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.maybeOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(l10n.myPostsLeaveTitle),
            content: Text(l10n.myPostsLeaveText),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.myPostsCancel),
              ),
              FilledButton(
                key: const Key('myPostsLeaveConfirm'),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.myPostsLeaveConfirm),
              ),
            ],
          ),
    );
    if (confirmed != true) return;
    try {
      await _api.leaveCommunity();
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.myPostsLeaveFailed)));
      return;
    }
    try {
      await (widget.store ?? CommunityStore()).clearFeed();
    } on Object {
      // The cache only holds public posts; the server side is done.
    }
    await clearShowcaseDishRefSalt();
    await widget.settings.setEnabled(false);
    router?.go('/');
  }

  Future<void> _turnOff() async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(l10n.myPostsTurnOffTitle),
            content: Text(l10n.myPostsTurnOffText),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.myPostsCancel),
              ),
              FilledButton(
                key: const Key('myPostsTurnOffConfirm'),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.myPostsTurnOffConfirm),
              ),
            ],
          ),
    );
    if (confirmed != true) return;
    await widget.settings.setEnabled(false);
    router.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.myPostsTitle.toUpperCase()} //'),
        actions: [
          PopupMenuButton<String>(
            key: const Key('myPostsMenu'),
            tooltip: l10n.myPostsMenu,
            icon: const Icon(AppIcons.moreVert),
            onSelected: (value) => value == 'leave' ? _leave() : _turnOff(),
            itemBuilder:
                (_) => [
                  PopupMenuItem(value: 'leave', child: Text(l10n.myPostsLeave)),
                  PopupMenuItem(value: 'off', child: Text(l10n.myPostsTurnOff)),
                ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (_loading && _posts.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Column(
                children: [
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _load,
                    child: Text(l10n.myPostsRetry),
                  ),
                ],
              )
            else if (_posts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.myPostsEmpty, textAlign: TextAlign.center),
              )
            else
              for (final post in _posts)
                _MyPostCard(post: post, onDelete: () => _delete(post)),
          ],
        ),
      ),
    );
  }
}

class _MyPostCard extends StatelessWidget {
  const _MyPostCard({required this.post, required this.onDelete});

  final MyPost post;
  final VoidCallback onDelete;

  static String _status(AppLocalizations l10n, String status) =>
      switch (status) {
        'in_review' => l10n.communityStatusInReview,
        'published' => l10n.myPostsStatusPublic,
        'rejected' => l10n.communityStatusRejected,
        'removed' => l10n.communityStatusRemoved,
        _ => status,
      };

  static String _restriction(AppLocalizations l10n, String value) =>
      switch (value) {
        'not_published' => l10n.myPostsRestrictionNotPublished,
        'removed' => l10n.myPostsRestrictionRemoved,
        'removed_everywhere' => l10n.myPostsRestrictionRemovedEverywhere,
        _ => value,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statement = post.statement;
    final locale = Localizations.localeOf(context).toString();
    final declined = post.status == 'rejected' || post.status == 'removed';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    post.title ?? '',
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Chip(
                  label: Text(_status(l10n, post.status)),
                  backgroundColor:
                      declined
                          ? scheme.errorContainer
                          : scheme.secondaryContainer,
                ),
              ],
            ),
            if (post.status == 'in_review')
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.myPostsInReviewHint,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (statement != null && declined) ...[
              const SizedBox(height: 12),
              Text(l10n.myPostsReasonsTitle, style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(
                l10n.myPostsRestriction(
                  _restriction(l10n, statement.restriction),
                ),
              ),
              _field(theme, l10n.myPostsGround, statement.ground),
              _field(theme, l10n.myPostsClause, statement.clause),
              _field(theme, l10n.myPostsFacts, statement.facts),
              const SizedBox(height: 6),
              Text(
                statement.automatedDetection
                    ? l10n.myPostsAutomatedYes
                    : l10n.myPostsAutomatedNo,
              ),
              Text(
                statement.automatedDecision
                    ? l10n.myPostsDecidedAutomatically
                    : l10n.myPostsDecidedByPerson,
              ),
              const SizedBox(height: 10),
              Text(l10n.myPostsRedressTitle, style: theme.textTheme.labelLarge),
              if (statement.redressUntil != null)
                Text(
                  l10n.myPostsRedress(
                    DateFormat.yMMMd(
                      locale,
                    ).format(statement.redressUntil!.toLocal()),
                  ),
                ),
              const SizedBox(height: 4),
              Text(l10n.myPostsRedressComplaint),
              Text(l10n.myPostsRedressOutOfCourt),
              Text(l10n.myPostsRedressCourt),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: Key('myPostDelete_${post.id}'),
                onPressed: onDelete,
                icon: const Icon(AppIcons.trash),
                label: Text(l10n.myPostsDelete),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(ThemeData theme, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(label, style: theme.textTheme.labelSmall), Text(value)],
      ),
    );
  }
}
