import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../utils/legal_links.dart';
import '../../utils/link_handler.dart';

/// Small persistent "AI-generated" label shown on AI answers and results.
///
/// The info button opens the short AI notice.
class AiGeneratedLabel extends StatelessWidget {
  const AiGeneratedLabel({super.key, this.trailing});

  /// Optional widget at the end of the row, e.g. the report flag.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(Icons.auto_awesome, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            label: l10n.componentsAiLabel,
            excludeSemantics: true,
            child: Text(
              l10n.componentsAiLabel,
              style: theme.textTheme.labelSmall?.copyWith(color: color),
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.componentsAiInfoTooltip,
          iconSize: 18,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: Icon(Icons.info_outline, color: color),
          onPressed: () => showAiNoticeSheet(context),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// One-line notice under the chat input.
class AiInputNotice extends StatelessWidget {
  const AiInputNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: () => showAiNoticeSheet(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 14, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.componentsAiInputNotice,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Friendly short version of the AI notice.
Future<void> showAiNoticeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final theme = Theme.of(sheetContext);
      Widget point(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          ],
        ),
      );
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.componentsAiNoticeTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            point(Icons.calculate_outlined, l10n.componentsAiNoticeEstimates),
            point(
              Icons.medical_services_outlined,
              l10n.componentsAiNoticeNotMedical,
            ),
            point(Icons.shield_outlined, l10n.componentsAiNoticeData),
            point(Icons.flag_outlined, l10n.componentsAiNoticeReport),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed:
                      () => LinkHandler.openUrl(
                        sheetContext,
                        LegalLinks.aiNoticeUrl,
                      ),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(l10n.screensLegalAiNoticeWeb),
                ),
                TextButton.icon(
                  onPressed:
                      () => LinkHandler.openUrl(
                        sheetContext,
                        LegalLinks.privacyPolicyUrl,
                      ),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(l10n.componentsAiConsentPrivacyLink),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text(l10n.componentsAiNoticeClose),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
