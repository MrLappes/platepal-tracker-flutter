import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

import '../../components/community/tester_card.dart';
import '../../services/community/community_settings.dart';
import '../../utils/legal_links.dart';

/// First open of the community: three short lines and the choice to browse or
/// not. Nothing is sent until the user chooses "Browse".
class CommunityIntroScreen extends StatelessWidget {
  const CommunityIntroScreen({
    super.key,
    this.settings = const CommunitySettings(),
    this.opener = openInBrowser,
  });

  final CommunitySettings settings;
  final CommunityUrlOpener opener;

  Future<void> _browse(BuildContext context) async {
    final router = GoRouter.of(context);
    await settings.setEnabled(true);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go('/community');
    }
  }

  void _notNow(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lines = [
      l10n.communityIntroLine1,
      l10n.communityIntroLine2,
      l10n.communityIntroLine3,
    ];
    return Scaffold(
      appBar: AppBar(title: Text('${l10n.communityTitle.toUpperCase()} //')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Center(child: Tilli(pose: TilliPose.share, size: 160)),
            const SizedBox(height: 24),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  line,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _browse(context),
              child: Text(l10n.communityIntroBrowse),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => _notNow(context),
              child: Text(l10n.communityIntroNotNow),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                TextButton(
                  onPressed:
                      () => opener(Uri.parse(LegalLinks.communityRulesUrl)),
                  child: Text(l10n.communityIntroRules),
                ),
                TextButton(
                  onPressed: () => context.push('/privacy'),
                  child: Text(l10n.communityIntroPrivacy),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
