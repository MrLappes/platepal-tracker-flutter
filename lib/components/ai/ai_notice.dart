import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../utils/legal_links.dart';
import '../../utils/link_handler.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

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
        Icon(AppIcons.sparkles, size: 14, color: color),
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
          icon: Icon(AppIcons.info, color: color),
          onPressed: () => showAiNoticeSheet(context),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Short notice under the chat input; wraps instead of cutting the
/// "not medical advice" part off on narrow screens.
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
              Icon(AppIcons.info, size: 14, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.componentsAiInputNotice,
                  maxLines: 2,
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
            point(AppIcons.calculator, l10n.componentsAiNoticeEstimates),
            point(
              AppIcons.medical,
              l10n.componentsAiNoticeNotMedical,
            ),
            point(AppIcons.shield, l10n.componentsAiNoticeData),
            point(AppIcons.flag, l10n.componentsAiNoticeReport),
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
                  icon: const Icon(AppIcons.openExternal, size: 18),
                  label: Text(l10n.screensLegalAiNoticeWeb),
                ),
                TextButton.icon(
                  onPressed:
                      () => LinkHandler.openUrl(
                        sheetContext,
                        LegalLinks.privacyPolicyUrl,
                      ),
                  icon: const Icon(AppIcons.openExternal, size: 18),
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
