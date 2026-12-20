import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../services/ai/ai_consent_service.dart';
import '../../utils/legal_links.dart';
import '../../utils/link_handler.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

/// Shows the AI data consent sheet for [mode].
///
/// Returns true when the user agreed (the consent is stored before the sheet
/// closes), false when they chose "Not now" or dismissed it.
Future<bool> showAiConsentSheet(
  BuildContext context, {
  required AiMode mode,
}) async {
  final accepted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => AiConsentSheet(mode: mode),
  );
  return accepted ?? false;
}

class AiConsentSheet extends StatefulWidget {
  const AiConsentSheet({super.key, required this.mode});

  final AiMode mode;

  @override
  State<AiConsentSheet> createState() => _AiConsentSheetState();
}

class _AiConsentSheetState extends State<AiConsentSheet> {
  bool _ageConfirmed = false;
  bool _saving = false;

  bool get _managed => widget.mode == AiMode.managed;

  Future<void> _accept() async {
    setState(() => _saving = true);
    await AiConsentService.grant(widget.mode);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget point(IconData icon, String title, String body) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(body, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );

    final canAccept = !_saving && (!_managed || _ageConfirmed);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.sparkles, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.componentsAiConsentTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _managed
                ? l10n.componentsAiConsentIntroManaged
                : l10n.componentsAiConsentIntroByok,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.componentsAiConsentEstimates,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 8),
          point(
            AppIcons.upload,
            l10n.componentsAiConsentSentTitle,
            l10n.componentsAiConsentSentBody,
          ),
          point(
            AppIcons.globe,
            l10n.componentsAiConsentWhereTitle,
            _managed
                ? l10n.componentsAiConsentWhereManaged
                : l10n.componentsAiConsentWhereByok,
          ),
          point(
            AppIcons.shield,
            l10n.componentsAiConsentTrainingTitle,
            _managed
                ? l10n.componentsAiConsentTrainingManaged
                : l10n.componentsAiConsentTrainingByok,
          ),
          TextButton.icon(
            onPressed:
                () => LinkHandler.openUrl(context, LegalLinks.privacyPolicyUrl),
            icon: const Icon(AppIcons.openExternal, size: 18),
            label: Text(l10n.componentsAiConsentPrivacyLink),
          ),
          if (_managed)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _ageConfirmed,
              onChanged:
                  _saving
                      ? null
                      : (value) =>
                          setState(() => _ageConfirmed = value ?? false),
              title: Text(l10n.componentsAiConsentAgeCheckbox),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              l10n.componentsAiConsentWithdrawNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed:
                    _saving ? null : () => Navigator.of(context).pop(false),
                child: Text(l10n.componentsAiConsentLater),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: canAccept ? _accept : null,
                child: Text(l10n.componentsAiConsentAccept),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Friendly "AI is switched off" explainer with a button to open the consent
/// sheet. Shown wherever an AI entry point is locked.
class AiLockedCard extends StatelessWidget {
  const AiLockedCard({super.key, required this.onReview});

  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(AppIcons.lock, size: 56, color: theme.colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          l10n.componentsAiLockedTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.componentsAiLockedBody,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onReview,
          icon: const Icon(AppIcons.shieldCheck),
          label: Text(l10n.componentsAiLockedButton),
        ),
      ],
    );
  }
}
