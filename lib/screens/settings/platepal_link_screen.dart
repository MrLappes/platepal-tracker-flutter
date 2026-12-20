import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/dishes/share_to_platepal.dart' show ExternalUrlOpener;
import '../../services/account/platepal_account_service.dart';
import '../../services/data/platepal_share.dart';
import '../../utils/legal_links.dart';
import '../../utils/link_handler.dart';

/// Connect or disconnect a PlatePal account (optional, voluntary). The
/// consent comes first; PlatePal then asks for a second confirmation.
class PlatePalLinkScreen extends StatefulWidget {
  const PlatePalLinkScreen({super.key, this.accountService, this.opener});

  final PlatePalAccountService? accountService;
  final ExternalUrlOpener? opener;

  @override
  State<PlatePalLinkScreen> createState() => _PlatePalLinkScreenState();
}

enum _LinkPhase {
  loading,
  signedOut,
  unavailable,
  consent,
  waiting,
  connected,
  error,
}

class _PlatePalLinkScreenState extends State<PlatePalLinkScreen>
    with WidgetsBindingObserver {
  late final PlatePalAccountService _service =
      widget.accountService ?? PlatePalAccountService();

  _LinkPhase _phase = _LinkPhase.loading;
  PlatePalLinkAttempt? _attempt;
  DateTime? _since;
  String? _notice;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from PlatePal: check whether it confirmed.
    if (state == AppLifecycleState.resumed && _phase == _LinkPhase.waiting) {
      _confirm(quiet: true);
    }
  }

  Future<bool> _open(Uri uri) async {
    if (widget.opener != null) return widget.opener!(uri);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  Future<void> _load() async {
    try {
      final status = await _service.linkStatus();
      if (!mounted) return;
      setState(() {
        _since = status.since;
        _phase =
            !status.available
                ? _LinkPhase.unavailable
                : status.linked
                ? _LinkPhase.connected
                : _LinkPhase.consent;
      });
    } on PlatePalAccountException catch (e) {
      if (!mounted) return;
      setState(
        () =>
            _phase = e.isUnauthorized ? _LinkPhase.signedOut : _LinkPhase.error,
      );
    } catch (_) {
      // Anything unexpected (e.g. no network) must not leave a spinner.
      if (!mounted) return;
      setState(() => _phase = _LinkPhase.error);
    }
  }

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final attempt = await _service.linkStart();
      if (!await _open(attempt.platePalUri)) {
        if (!mounted) return;
        setState(() => _notice = l10n.screensMealsPlatePalNotInstalledMessage);
        return;
      }
      if (!mounted) return;
      setState(() {
        _attempt = attempt;
        _notice = null;
        _phase = _LinkPhase.waiting;
      });
    } on PlatePalAccountException catch (e) {
      if (!mounted) return;
      setState(() => _notice = _message(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _message(AppLocalizations l10n, PlatePalAccountException e) {
    switch (e.code) {
      case 'platepal_link_conflict':
        return l10n.screensPlatePalLinkConflict;
      case 'platepal_link_not_found':
        return l10n.screensPlatePalLinkExpired;
      case 'platepal_link_unavailable':
        return l10n.screensPlatePalLinkUnavailable;
      default:
        return l10n.screensPlatePalLinkError;
    }
  }

  Future<void> _confirm({bool quiet = false}) async {
    final attempt = _attempt;
    if (attempt == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final since = await _service.linkConfirm(attempt);
      if (!mounted) return;
      setState(() {
        _attempt = null;
        _since = since ?? DateTime.now();
        _phase = _LinkPhase.connected;
        _notice = null;
      });
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.screensPlatePalLinkDone)),
      );
    } on PlatePalAccountException catch (e) {
      if (!mounted) return;
      if (e.code == 'platepal_link_pending') {
        if (!quiet) setState(() => _notice = null);
      } else {
        // Declined, expired or a conflict: nothing was stored.
        setState(() {
          _attempt = null;
          _phase = _LinkPhase.consent;
          _notice = _message(l10n, e);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder:
              (dialogContext) => AlertDialog(
                title: Text(l10n.screensPlatePalLinkDisconnectTitle),
                content: Text(l10n.screensPlatePalLinkDisconnectBody),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: Text(
                      l10n.componentsChatBotProfileCustomizationDialogCancel,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: Text(l10n.screensPlatePalLinkDisconnect),
                  ),
                ],
              ),
        ) ??
        false;
    if (!confirmed || !mounted) return;
    try {
      await _service.linkDisconnect();
      if (!mounted) return;
      setState(() {
        _phase = _LinkPhase.consent;
        _since = null;
      });
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.screensPlatePalLinkDisconnected)),
      );
    } on PlatePalAccountException {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.screensPlatePalLinkError)),
      );
    }
  }

  Widget _bullets(String head, List<String> lines) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(head, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [const Text('\u2022  '), Expanded(child: Text(line))],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screensPlatePalLinkTitle)),
      body: switch (_phase) {
        _LinkPhase.loading => const Center(child: CircularProgressIndicator()),
        _LinkPhase.signedOut => _centered(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.screensPlatePalLinkSignInFirst,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  await context.push('/settings/account');
                  if (!mounted) return;
                  setState(() => _phase = _LinkPhase.loading);
                  await _load();
                },
                child: Text(l10n.screensAccountLogin),
              ),
            ],
          ),
        ),
        _LinkPhase.unavailable => _centered(
          Text(
            l10n.screensPlatePalLinkUnavailable,
            textAlign: TextAlign.center,
          ),
        ),
        _LinkPhase.error => _centered(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.screensPlatePalLinkError, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  setState(() => _phase = _LinkPhase.loading);
                  _load();
                },
                child: Text(l10n.screensPlatePalLinkCheckAgain),
              ),
            ],
          ),
        ),
        _LinkPhase.consent => ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Icon(
              AppIcons.link,
              size: 32,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.screensPlatePalLinkConsentTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(l10n.screensPlatePalLinkLead),
            _bullets(l10n.screensPlatePalLinkStoredHead, [
              l10n.screensPlatePalLinkStored1,
              l10n.screensPlatePalLinkStored2,
              l10n.screensPlatePalLinkStored3,
            ]),
            _bullets(l10n.screensPlatePalLinkNotSharedHead, [
              l10n.screensPlatePalLinkNotShared1,
              l10n.screensPlatePalLinkNotShared2,
              l10n.screensPlatePalLinkNotShared3,
            ]),
            TextButton(
              onPressed:
                  () =>
                      LinkHandler.openUrl(context, LegalLinks.privacyPolicyUrl),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(l10n.screensPlatePalLinkPrivacy),
              ),
            ),
            if (_notice != null) ...[
              const SizedBox(height: 8),
              Text(_notice!, style: TextStyle(color: theme.colorScheme.error)),
              if (_notice == l10n.screensMealsPlatePalNotInstalledMessage)
                TextButton(
                  onPressed: () => _open(platePalPlayStoreUri),
                  child: Text(l10n.screensMealsPlatePalGetApp),
                ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.canPop() ? context.pop() : null,
                    child: Text(
                      l10n.componentsChatBotProfileCustomizationDialogCancel,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _busy ? null : _start,
                    child: Text(l10n.screensPlatePalLinkContinue),
                  ),
                ),
              ],
            ),
          ],
        ),
        _LinkPhase.waiting => _centered(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(AppIcons.hourglass, size: 32),
              const SizedBox(height: 12),
              Text(
                l10n.screensPlatePalLinkWaiting,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : () => _confirm(),
                child: Text(l10n.screensPlatePalLinkCheckAgain),
              ),
              TextButton(
                onPressed:
                    () => setState(() {
                      _attempt = null;
                      _phase = _LinkPhase.consent;
                    }),
                child: Text(
                  l10n.componentsChatBotProfileCustomizationDialogCancel,
                ),
              ),
            ],
          ),
        ),
        _LinkPhase.connected => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      AppIcons.link,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.screensPlatePalLinkConnected),
                    subtitle:
                        _since == null
                            ? null
                            : Text(
                              l10n.screensPlatePalLinkSince(
                                DateFormat.yMMMd(
                                  Localizations.localeOf(context).toString(),
                                ).format(_since!.toLocal()),
                              ),
                            ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(AppIcons.mail),
                    title: Text(l10n.screensPlatePalInboxTitle),
                    subtitle: Text(l10n.screensPlatePalInboxSubtitle),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () => context.push('/settings/platepal-inbox'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(AppIcons.linkOff),
                    title: Text(l10n.screensPlatePalLinkDisconnect),
                    onTap: _disconnect,
                  ),
                ],
              ),
            ),
          ],
        ),
      },
    );
  }

  Widget _centered(Widget child) =>
      Center(child: Padding(padding: const EdgeInsets.all(24), child: child));
}
