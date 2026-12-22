import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../models/showcase_post.dart';
import '../../services/community/social_api.dart';
import '../../utils/legal_links.dart';
import 'showcase_messages.dart';
import 'tester_card.dart' show CommunityUrlOpener, openInBrowser;

final RegExp _handlePattern = RegExp(r'^[a-z][a-z0-9_]{2,19}$');

/// True for a handle the server accepts (it also keeps a list of reserved
/// words, so this is a first check, not the last).
bool isValidHandle(String handle) => _handlePattern.hasMatch(handle);

/// The first-post gate: handle, public name, avatar, the rules and "16 or
/// older". Returns the account state after joining, or null when the user
/// closed the sheet.
Future<SocialMe?> showJoinShowcaseSheet(
  BuildContext context, {
  required SocialApi api,
  CommunityUrlOpener opener = openInBrowser,
}) {
  return showModalBottomSheet<SocialMe>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => JoinShowcaseSheet(api: api, opener: opener),
  );
}

class JoinShowcaseSheet extends StatefulWidget {
  const JoinShowcaseSheet({
    super.key,
    required this.api,
    this.opener = openInBrowser,
  });

  final SocialApi api;
  final CommunityUrlOpener opener;

  @override
  State<JoinShowcaseSheet> createState() => _JoinShowcaseSheetState();
}

class _JoinShowcaseSheetState extends State<JoinShowcaseSheet> {
  final _handle = TextEditingController();
  final _name = TextEditingController();
  String _avatar = 'tilli-1';
  bool _rules = false;

  /// Null until the person answered; "No" is a full answer.
  bool? _age16;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _handle.dispose();
    _name.dispose();
    super.dispose();
  }

  String get _nameValue => _name.text.trim();
  bool get _handleOk => isValidHandle(_handle.text);
  bool get _nameOk => _nameValue.isNotEmpty && _nameValue.runes.length <= 30;
  bool get _ready => _handleOk && _nameOk && _rules && _age16 == true && !_busy;

  Future<void> _join() async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final me = await widget.api.saveProfile(
        handle: _handle.text,
        displayName: _nameValue,
        avatar: _avatar,
        locale: locale,
        rulesVersion: LegalLinks.communityRulesVersion,
        age16: true,
      );
      if (mounted) Navigator.of(context).pop(me);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = showcaseErrorMessage(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.joinTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(l10n.joinIntro, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            TextField(
              key: const Key('joinHandle'),
              controller: _handle,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                TextInputFormatter.withFunction(
                  (old, next) =>
                      next.copyWith(text: next.text.toLowerCase().trim()),
                ),
                LengthLimitingTextInputFormatter(20),
              ],
              decoration: InputDecoration(
                labelText: l10n.joinHandle,
                prefixText: '@',
                helperText: l10n.joinHandleHelp,
                errorText:
                    _handle.text.isNotEmpty && !_handleOk
                        ? l10n.joinHandleInvalid
                        : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('joinDisplayName'),
              controller: _name,
              maxLength: 30,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.joinDisplayName,
                counterText: '',
                errorText:
                    _name.text.isNotEmpty && !_nameOk
                        ? l10n.joinDisplayNameInvalid
                        : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Text(l10n.joinAvatar, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                for (final id in showcaseAvatarIds.toList()..sort())
                  _AvatarChoice(
                    key: Key('joinAvatar_$id'),
                    // Letter circles until the Tilli artwork ships.
                    label: id.substring(id.length - 1),
                    selected: _avatar == id,
                    onTap: () => setState(() => _avatar = id),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.joinAgeTitle, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const Key('joinAgeYes'),
                  label: Text(l10n.joinAgeYes),
                  selected: _age16 == true,
                  onSelected: (_) => setState(() => _age16 = true),
                ),
                ChoiceChip(
                  key: const Key('joinAgeNo'),
                  label: Text(l10n.joinAgeNo),
                  selected: _age16 == false,
                  onSelected: (_) => setState(() => _age16 = false),
                ),
              ],
            ),
            if (_age16 == false)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.joinUnderAge,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(l10n.joinNoPeople, style: theme.textTheme.bodyMedium),
            CheckboxListTile(
              key: const Key('joinRules'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _rules,
              onChanged: (value) => setState(() => _rules = value ?? false),
              title: Text(l10n.joinRules),
            ),
            Wrap(
              children: [
                TextButton(
                  onPressed:
                      () => widget.opener(
                        Uri.parse(LegalLinks.communityRulesUrl),
                      ),
                  child: Text(l10n.joinRulesLink),
                ),
                TextButton(
                  onPressed:
                      () =>
                          widget.opener(Uri.parse(LegalLinks.privacyPolicyUrl)),
                  child: Text(l10n.joinPrivacyLink),
                ),
              ],
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            ElevatedButton(
              key: const Key('joinSubmit'),
              onPressed: _ready ? _join : null,
              child: Text(l10n.joinSubmit),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarChoice extends StatelessWidget {
  const _AvatarChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkResponse(
      onTap: onTap,
      radius: 28,
      child: CircleAvatar(
        radius: 22,
        backgroundColor:
            selected ? scheme.primary : scheme.surfaceContainerHighest,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
