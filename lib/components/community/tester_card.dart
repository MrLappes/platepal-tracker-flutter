import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/legal_links.dart';

/// Opens [uri] outside the app; true when something took it.
typedef CommunityUrlOpener = Future<bool> Function(Uri uri);

/// Hands [text] to the system share sheet.
typedef CommunityTextSharer = Future<void> Function(String text);

Future<bool> openInBrowser(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

Future<void> shareText(String text) async {
  await SharePlus.instance.share(ShareParams(text: text));
}

/// Asks someone who already uses the Tracker (so is a tester of it) to test
/// PlatePal and to pass the Tracker's steps page on. No Play link lives in
/// the app: both buttons use the steps pages on plate-pal.de.
class TesterCard extends StatelessWidget {
  const TesterCard({
    super.key,
    required this.onDismiss,
    this.opener = openInBrowser,
    this.sharer = shareText,
  });

  final VoidCallback onDismiss;
  final CommunityUrlOpener opener;
  final CommunityTextSharer sharer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.communityTesterTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.communityTesterDismiss,
                  icon: const Icon(AppIcons.close),
                  onPressed: onDismiss,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                l10n.communityTesterText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed:
                      () => opener(Uri.parse(LegalLinks.testPlatePalUrl)),
                  child: Text(l10n.communityTesterTestPlatePal),
                ),
                OutlinedButton(
                  onPressed:
                      () => sharer(
                        l10n.communityTesterInviteText(
                          LegalLinks.testTrackerUrl,
                        ),
                      ),
                  child: Text(l10n.communityTesterInvite),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
