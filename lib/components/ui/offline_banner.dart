import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

import '../../services/account/cloud_sync_policy.dart';

/// One calm line with the offline Tilli while the device has no connection.
/// Nothing is shown online, or when the platform cannot report connectivity.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key, this.source});

  /// Connectivity source; defaults to the platform plugin.
  final ConnectivitySource? source;

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  late final ConnectivitySource _source =
      widget.source ?? PluginConnectivitySource();
  StreamSubscription<dynamic>? _subscription;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      _apply(await _source.check());
      _subscription = _source.changes.listen(_apply, onError: (_) {});
    } catch (_) {
      // No connectivity information: stay quiet instead of guessing.
    }
  }

  void _apply(List<dynamic> results) {
    final offline =
        CloudSyncPolicy.decide(results.cast(), false) ==
        CloudUploadDecision.offline;
    if (mounted && offline != _offline) setState(() => _offline = offline);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_offline) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: theme.colorScheme.surfaceContainerHighest,
        child: Row(
          children: [
            const Tilli(pose: TilliPose.offline, size: 32, animate: false),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context).componentsUiOfflineBanner,
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
