import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/ai/ai_notice.dart';
import '../../services/ai/ai_consent_service.dart';
import '../../services/health_service.dart';
import '../../utils/feedback_mail.dart';
import '../../utils/legal_links.dart';
import '../../utils/link_handler.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

/// Impressum, privacy, terms, AI notice, licenses and AI consent management.
class LegalScreen extends StatefulWidget {
  const LegalScreen({super.key});

  @override
  State<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends State<LegalScreen> {
  List<AiConsentRecord> _consents = const [];
  bool _healthConnected = false;

  @override
  void initState() {
    super.initState();
    _loadConsents();
    _loadHealth();
  }

  Future<void> _loadHealth() async {
    final service = HealthService();
    await service.loadConnectionStatus();
    if (mounted) setState(() => _healthConnected = service.isConnected);
  }

  Future<void> _disconnectHealth() async {
    final l10n = AppLocalizations.of(context);
    await HealthService().disconnectFromHealth();
    if (!mounted) return;
    setState(() => _healthConnected = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.screensLegalHealthDisconnected)),
    );
  }

  Future<void> _loadConsents() async {
    final records = <AiConsentRecord>[];
    for (final mode in AiMode.values) {
      final record = await AiConsentService.read(mode);
      if (record != null && record.version == LegalLinks.aiConsentVersion) {
        records.add(record);
      }
    }
    if (mounted) setState(() => _consents = records);
  }

  Future<void> _withdraw() async {
    final l10n = AppLocalizations.of(context);
    await AiConsentService.withdrawAll();
    await _loadConsents();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.screensLegalConsentWithdrawn)));
  }

  Future<void> _mailImpressum() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri(scheme: 'mailto', path: developerContactEmail),
      );
    } catch (_) {}
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.screensMenuNoEmailApp(developerContactEmail)),
        ),
      );
    }
  }

  Future<void> _showLicenses() async {
    String? version;
    try {
      version = (await PackageInfo.fromPlatform()).version;
    } catch (_) {}
    if (!mounted) return;
    showLicensePage(
      context: context,
      applicationName: 'PlatePal Tracker',
      applicationVersion: version,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget tile({
      required IconData icon,
      required String title,
      String? subtitle,
      required VoidCallback onTap,
      bool external = false,
    }) => ListTile(
      minTileHeight: 56,
      leading: Icon(icon, color: scheme.primary),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: Icon(external ? AppIcons.openExternal : AppIcons.chevronRight),
      onTap: onTap,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.screensLegalTitle),
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: scheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcons.heart, color: scheme.onSecondaryContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.screensLegalDisclaimerTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.screensLegalDisclaimerBody,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                tile(
                  icon: AppIcons.shieldInfo,
                  title: l10n.screensLegalPrivacy,
                  subtitle: l10n.screensLegalPrivacySubtitle,
                  external: true,
                  onTap:
                      () => LinkHandler.openUrl(
                        context,
                        LegalLinks.privacyPolicyUrl,
                      ),
                ),
                tile(
                  icon: AppIcons.phone,
                  title: l10n.screensLegalPrivacyInApp,
                  subtitle: l10n.screensPrivacyMenuSubtitle,
                  onTap: () => context.push('/privacy'),
                ),
                tile(
                  icon: AppIcons.document,
                  title: l10n.screensLegalTerms,
                  external: true,
                  onTap:
                      () => LinkHandler.openUrl(context, LegalLinks.termsUrl),
                ),
                tile(
                  icon: AppIcons.document,
                  title: l10n.communityIntroRules,
                  external: true,
                  onTap:
                      () => LinkHandler.openUrl(
                        context,
                        LegalLinks.communityRulesUrl,
                      ),
                ),
                tile(
                  icon: AppIcons.sparkles,
                  title: l10n.screensLegalAiNotice,
                  subtitle: l10n.screensLegalAiNoticeSubtitle,
                  onTap: () => showAiNoticeSheet(context),
                ),
                tile(
                  icon: AppIcons.openExternal,
                  title: l10n.screensLegalAiNoticeWeb,
                  external: true,
                  onTap:
                      () =>
                          LinkHandler.openUrl(context, LegalLinks.aiNoticeUrl),
                ),
                tile(
                  icon: AppIcons.code,
                  title: l10n.screensLegalLicenses,
                  onTap: _showLicenses,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(AppIcons.gavel, color: scheme.primary),
                      const SizedBox(width: 12),
                      Text(
                        l10n.screensLegalImpressum,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.screensLegalImpressumProvider),
                  const SizedBox(height: 4),
                  const SelectableText(
                    'Mike Busam\nPater-Frey-Ring 75\n86698 Oberndorf am Lech\nDeutschland',
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      alignment: Alignment.centerLeft,
                    ),
                    onPressed: _mailImpressum,
                    icon: const Icon(AppIcons.mail),
                    label: Text(developerContactEmail),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      alignment: Alignment.centerLeft,
                    ),
                    onPressed:
                        () => LinkHandler.openUrl(
                          context,
                          LegalLinks.impressumUrl,
                        ),
                    icon: const Icon(AppIcons.openExternal),
                    label: Text(l10n.screensLegalImpressumWeb),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(AppIcons.shieldCheck, color: scheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.screensLegalConsentTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_consents.isEmpty)
                    Text(l10n.screensLegalConsentNone)
                  else
                    for (final record in _consents)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          l10n.screensLegalConsentGiven(
                            record.mode == AiMode.managed
                                ? l10n.screensLegalConsentModeManaged
                                : l10n.screensLegalConsentModeOwnKey,
                            DateFormat.yMMMd(
                              l10n.localeName,
                            ).format(record.acceptedAt.toLocal()),
                          ),
                        ),
                      ),
                  if (_consents.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _withdraw,
                      icon: const Icon(AppIcons.block),
                      label: Text(l10n.screensLegalConsentWithdraw),
                    ),
                  ],
                  if (_healthConnected) ...[
                    const SizedBox(height: 16),
                    Text(l10n.screensLegalHealthConnected),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _disconnectHealth,
                      icon: const Icon(AppIcons.block),
                      label: Text(l10n.screensLegalHealthDisconnect),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
