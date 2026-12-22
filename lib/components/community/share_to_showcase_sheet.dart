
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

import '../../models/dish.dart';
import '../../models/showcase_post.dart';
import '../../services/account/cloud_sync_policy.dart';
import '../../services/community/dish_ref.dart';
import '../../services/community/post_payload.dart';
import '../../services/community/social_api.dart';
import '../../utils/image_utils.dart';
import '../dishes/share_to_platepal.dart';
import 'join_showcase_sheet.dart';
import 'post_card.dart';
import 'showcase_messages.dart';

/// Picks the photo for a post and returns its bytes, or null when the user
/// cancelled. Tests pass their own.
typedef ShowcasePhotoPicker = Future<Uint8List?> Function(BuildContext context);

/// Re-encodes the picked photo (see [prepareShowcaseJpeg]). The default runs
/// it off the UI thread.
typedef ShowcasePhotoPreparer = Future<Uint8List> Function(Uint8List source);

Future<Uint8List> _prepareInBackground(Uint8List source) =>
    compute(prepareShowcaseJpeg, source);

Future<Uint8List?> _pickFromDevice(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder:
        (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(AppIcons.camera),
                title: Text(l10n.sharePhotoCamera),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(AppIcons.image),
                title: Text(l10n.sharePhotoGallery),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        ),
  );
  if (source == null) return null;
  try {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 3200,
      maxHeight: 3200,
    );
    return await file?.readAsBytes();
  } on Object {
    return null;
  }
}

/// "Share to showcase" of a dish: asks the server who the person is, shows the
/// join sheet when they have no community profile yet, then the share sheet.
Future<void> showShareToShowcase(
  BuildContext context,
  Dish dish, {
  SocialApi? api,
  CloudSyncPolicy? policy,
  ShowcasePhotoPicker? pickPhoto,
  ShowcasePhotoPreparer? prepare,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final social = api ?? SocialApi();
  SocialMe me;
  try {
    me = await social.me();
  } on Object catch (error) {
    messenger?.showSnackBar(
      SnackBar(content: Text(showcaseErrorMessage(l10n, error))),
    );
    return;
  }
  if (!context.mounted) return;
  if (!me.joined) {
    final joined = await showJoinShowcaseSheet(context, api: social);
    if (joined == null || !context.mounted) return;
    me = joined;
  }
  if (!me.canSubmit) {
    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(l10n.sharePausedTitle),
            content: Text(l10n.sharePausedText),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.shareClose),
              ),
            ],
          ),
    );
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder:
        (_) => ShareToShowcaseSheet(
          dish: dish,
          me: me,
          api: social,
          policy: policy ?? CloudSyncPolicy(),
          pickPhoto: pickPhoto ?? _pickFromDevice,
          prepare: prepare ?? _prepareInBackground,
        ),
  );
}

class ShareToShowcaseSheet extends StatefulWidget {
  const ShareToShowcaseSheet({
    super.key,
    required this.dish,
    required this.me,
    required this.api,
    required this.policy,
    required this.pickPhoto,
    required this.prepare,
  });

  final Dish dish;
  final SocialMe me;
  final SocialApi api;
  final CloudSyncPolicy policy;
  final ShowcasePhotoPicker pickPhoto;
  final ShowcasePhotoPreparer prepare;

  @override
  State<ShareToShowcaseSheet> createState() => _ShareToShowcaseSheetState();
}

class _ShareToShowcaseSheetState extends State<ShareToShowcaseSheet> {
  final _caption = TextEditingController();
  Uint8List? _photo;
  String? _mediaId;
  bool _photoUnreadable = false;
  bool _includeNutrition = true;
  bool _rights = false;
  bool _busy = false;
  bool _mobileBlocked = false;
  bool _mobileOnce = false;
  String? _error;
  bool _sent = false;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  /// What would be sent, or why it cannot be sent. The preview and the upload
  /// both use this one result.
  ({Map<String, dynamic>? payload, PostPayloadError? error}) _build(
    String lang,
  ) {
    try {
      return (
        payload: buildPostPayload(
          widget.dish,
          caption: _caption.text,
          lang: lang,
          includeNutrition: _includeNutrition,
        ),
        error: null,
      );
    } on PostPayloadException catch (exception) {
      return (payload: null, error: exception.error);
    }
  }

  Future<void> _pick() async {
    final bytes = await widget.pickPhoto(context);
    if (bytes == null || !mounted) return;
    try {
      final prepared = await widget.prepare(bytes);
      if (!mounted) return;
      setState(() {
        _photo = prepared;
        _mediaId = null;
        _photoUnreadable = false;
        _error = null;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _photo = null;
        _mediaId = null;
        _photoUnreadable = true;
      });
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final built = _build(lang);
    final payload = built.payload;
    final photo = _photo;
    if (payload == null || photo == null || !_rights || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _mobileBlocked = false;
    });
    try {
      final decision = await widget.policy.checkUploadAllowed();
      if (decision == CloudUploadDecision.offline) {
        if (mounted) {
          setState(() {
            _busy = false;
            _error = l10n.shareOffline;
          });
        }
        return;
      }
      if (decision == CloudUploadDecision.mobileDataBlocked && !_mobileOnce) {
        if (mounted) {
          setState(() {
            _busy = false;
            _mobileBlocked = true;
          });
        }
        return;
      }
      final mediaId = _mediaId ?? await widget.api.uploadMedia(photo);
      _mediaId = mediaId;
      final ref = await showcaseDishRef(widget.dish.id);
      await widget.api.submitPost(
        payload: payload,
        mediaId: mediaId,
        includeNutrition: _includeNutrition,
        rightsConfirmed: true,
        dishRef: ref,
      );
      if (mounted) setState(() => _sent = true);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = showcaseErrorMessage(l10n, error));
    } finally {
      _mobileOnce = false;
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _useMobileOnce() async {
    _mobileOnce = true;
    await _submit();
  }

  void _openMyPosts() {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push('/community/my-posts');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: _sent ? _sentView(l10n, theme) : _form(l10n, theme),
      ),
    );
  }

  Widget _sentView(AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.shareSentTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(l10n.shareSentText, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _openMyPosts,
          child: Text(l10n.shareOpenMyPosts),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.shareDone),
        ),
      ],
    );
  }

  Widget _form(AppLocalizations l10n, ThemeData theme) {
    final scheme = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final built = _build(lang);
    final payload = built.payload;
    final canShare = payload != null && _photo != null && _rights && !_busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.shareTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Text(l10n.sharePreview, style: theme.textTheme.labelLarge),
        if (payload != null)
          KeyedSubtree(
            key: const Key('sharePreview'),
            child: PostCard(
              post: _previewPost(payload),
              preview: true,
              onOpen: () {},
              onAdd: () {},
              onMenu: (_) {},
              imageOverride: _photo == null ? null : MemoryImage(_photo!),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '${l10n.sharePreviewUnavailable} '
              '${payloadErrorMessage(l10n, built.error!)}',
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ),
        OutlinedButton.icon(
          key: const Key('shareAddPhoto'),
          onPressed: _busy ? null : _pick,
          icon: const Icon(AppIcons.camera),
          label: Text(
            _photo == null ? l10n.shareAddPhoto : l10n.shareChangePhoto,
          ),
        ),
        if (_photoUnreadable)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.sharePhotoUnreadable,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          )
        else if (_photo == null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.sharePhotoRequired,
              style: theme.textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('shareCaption'),
          controller: _caption,
          maxLines: 3,
          minLines: 1,
          maxLength: 600,
          decoration: InputDecoration(labelText: l10n.shareCaptionLabel),
          onChanged: (_) => setState(() {}),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.shareIncludeNutrition),
          subtitle: Text(l10n.shareIncludeNutritionHint),
          trailing: Switch(
            key: const Key('shareIncludeNutrition'),
            value: _includeNutrition,
            onChanged: (value) => setState(() => _includeNutrition = value),
          ),
        ),
        const SizedBox(height: 4),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(AppIcons.share, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.shareAudienceEveryone,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(l10n.shareReviewNote, style: theme.textTheme.bodySmall),
                const SizedBox(height: 6),
                Text(l10n.shareProfileLine, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
        CheckboxListTile(
          key: const Key('shareRights'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _rights,
          onChanged: (value) => setState(() => _rights = value ?? false),
          title: Text(l10n.shareRights),
        ),
        if (_mobileBlocked) ...[
          Text(l10n.shareMobileData, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('shareUseMobileOnce'),
            onPressed: _busy ? null : _useMobileOnce,
            child: Text(l10n.shareUseMobileOnce),
          ),
          const SizedBox(height: 8),
        ],
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _error!,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ),
        ElevatedButton(
          key: const Key('shareSubmit'),
          onPressed: canShare ? _submit : null,
          child: Text(_busy ? l10n.shareSending : l10n.shareSubmit),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => shareDishToPlatePal(context, widget.dish),
          child: Text(l10n.screensMealsShareToPlatePal),
        ),
      ],
    );
  }

  /// The card as the feed will show it, built from the payload that is sent.
  ShowcasePost _previewPost(Map<String, dynamic> payload) {
    final profile = widget.me.profile;
    return ShowcasePost.fromJson({
      ...payload,
      'id': 'preview',
      'origin': 'tracker',
      'author': {
        'public_id': profile?.handle ?? 'me',
        'name': profile?.handle ?? 'me',
        'avatar': profile?.avatar,
        'kind': 'user',
      },
      'image': null,
      'published_at': DateTime.now().toUtc().toIso8601String(),
      'stats': {'imports': 0},
    });
  }
}
