import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../../models/dish.dart';
import '../../services/account/cloud_sync_policy.dart';
import '../../services/account/platepal_account_service.dart';
import '../../services/secure_key_store.dart';
import '../../services/storage/dish_service.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class CloudDishesScreen extends StatefulWidget {
  const CloudDishesScreen({
    super.key,
    this.accountService,
    this.dishService,
    this.syncPolicy,
  });

  final PlatePalAccountService? accountService;
  final DishService? dishService;
  final CloudSyncPolicy? syncPolicy;

  @override
  State<CloudDishesScreen> createState() => _CloudDishesScreenState();
}

class _CloudDishesScreenState extends State<CloudDishesScreen> {
  late final PlatePalAccountService _service;
  late final DishService _dishService;
  late final CloudSyncPolicy _syncPolicy;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  bool _loading = true;
  bool _signedIn = false;
  bool _syncEnabled = false;
  bool _busySync = false;
  bool _allowMobileData = false;
  CloudUploadDecision _uploadDecision = CloudUploadDecision.allowed;
  String? _error;
  String? _accountEmail;
  List<Dish> _local = const [];
  CloudDishCollection _cloud = const CloudDishCollection(
    own: [],
    sharedWithMe: [],
  );
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _service = widget.accountService ?? PlatePalAccountService();
    _dishService = widget.dishService ?? DishService();
    _syncPolicy = widget.syncPolicy ?? CloudSyncPolicy();
    _subscribeConnectivity();
    _load();
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  void _subscribeConnectivity() {
    try {
      _connectivitySub = _syncPolicy.changes.listen(
        (_) => _runSync(),
        onError: (_) {},
      );
    } catch (_) {
      // Connectivity updates are optional; pull-to-refresh still retries.
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final token = await SecureKeyStore.readAccountToken();
      final storedEmail = await _service.storedEmail();
      if (!mounted) return;
      if (token == null ||
          token.isEmpty ||
          storedEmail == null ||
          storedEmail.isEmpty) {
        setState(() {
          _signedIn = false;
          _accountEmail = null;
          _syncEnabled = false;
          _local = const [];
          _cloud = const CloudDishCollection(own: [], sharedWithMe: []);
        });
        return;
      }
      final allowMobile = await _syncPolicy.allowMobileData();
      final decision = await _syncPolicy.checkUploadAllowed();
      final local = await _dishService.getAllDishes();
      if (!mounted) return;
      final syncEnabled = await _service.isCloudSyncEnabled(storedEmail);
      var cloud = _cloud;
      var effectiveDecision = decision;
      if (decision == CloudUploadDecision.allowed) {
        try {
          final account = await _service.fetchAccount();
          if (account == null) {
            if (!mounted) return;
            setState(() {
              _signedIn = false;
              _accountEmail = null;
              _syncEnabled = false;
              _allowMobileData = allowMobile;
              _uploadDecision = decision;
              _local = const [];
              _cloud = const CloudDishCollection(own: [], sharedWithMe: []);
            });
            return;
          }
          if (syncEnabled) {
            cloud = await _service.syncAllDishes(local);
          } else {
            cloud = await _service.listCloudDishes();
            if (cloud.own.isNotEmpty) {
              await _service.clearCloudDishes();
              cloud = await _service.listCloudDishes();
            }
          }
        } catch (_) {
          // The device may be offline even though connectivity reports Wi-Fi.
          // Keep the local app usable and retry on refresh/connectivity changes.
          effectiveDecision = CloudUploadDecision.offline;
        }
      }
      if (!mounted) return;
      setState(() {
        _signedIn = true;
        _accountEmail = storedEmail;
        _syncEnabled = syncEnabled;
        _allowMobileData = allowMobile;
        _uploadDecision = effectiveDecision;
        _local = local;
        _cloud = cloud;
      });
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _signedIn = false;
        _error =
            error is PlatePalAccountException
                ? error.message
                : l10n.screensCloudDishesLoadFailed;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  CloudDish? _ownCopy(String dishId) {
    for (final item in _cloud.own) {
      if (item.id == dishId) return item;
    }
    return null;
  }

  Future<void> _reloadCloud() async {
    final cloud = await _service.listCloudDishes();
    if (!mounted) return;
    setState(() => _cloud = cloud);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleSyncAll(bool enable) async {
    final email = _accountEmail;
    if (_busySync || email == null || email.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    if (!enable) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text(l10n.screensCloudDishesSyncConfirmTitle),
              content: Text(l10n.screensCloudDishesSyncConfirmBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(
                    l10n.componentsChatBotProfileCustomizationDialogCancel,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l10n.screensCloudDishesSyncConfirmAction),
                ),
              ],
            ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() {
      _syncEnabled = enable;
      _error = null;
    });
    try {
      await _service.setCloudSyncEnabled(email, enable);
    } catch (error) {
      if (!mounted) return;
      setState(() => _syncEnabled = !enable);
      _showMessage(l10n.screensCloudDishesSyncFailed);
      return;
    }
    if (!mounted) return;
    await _runSync(userInitiated: true);
  }

  /// Reconciles online state with the all-or-nothing preference, but only
  /// uploads/removes when the current connection policy allows it. Offline and
  /// mobile-data-blocked states stay local and retry later.
  Future<void> _runSync({bool userInitiated = false}) async {
    if (_busySync || !_signedIn || _accountEmail == null) return;
    setState(() {
      _busySync = true;
      if (userInitiated) _error = null;
    });
    try {
      final email = _accountEmail!;
      final decision = await _syncPolicy.checkUploadAllowed();
      if (!mounted) return;
      setState(() => _uploadDecision = decision);
      if (decision != CloudUploadDecision.allowed) return;

      if (_syncEnabled) {
        final local = await _dishService.getAllDishes();
        final cloud = await _service.syncAllDishes(local);
        await _service.setCloudSyncEnabled(email, true);
        if (!mounted) return;
        setState(() {
          _local = local;
          _cloud = cloud;
          _error = null;
        });
      } else {
        var cloud = await _service.listCloudDishes();
        if (cloud.own.isNotEmpty) {
          await _service.clearCloudDishes();
          cloud = await _service.listCloudDishes();
        }
        await _service.setCloudSyncEnabled(email, false);
        if (!mounted) return;
        setState(() {
          _cloud = cloud;
          _error = null;
        });
      }
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _uploadDecision = CloudUploadDecision.offline;
        _error =
            _syncEnabled
                ? l10n.screensCloudDishesSyncFailed
                : l10n.screensCloudDishesClearFailed;
      });
    } finally {
      if (mounted) setState(() => _busySync = false);
    }
  }

  Future<void> _toggleMobileData(bool allow) async {
    if (_busySync) return;
    setState(() => _allowMobileData = allow);
    await _syncPolicy.setAllowMobileData(allow);
    if (!mounted) return;
    if (allow) {
      await _runSync(userInitiated: true);
    } else {
      final decision = await _syncPolicy.checkUploadAllowed();
      if (mounted) setState(() => _uploadDecision = decision);
    }
  }

  Future<void> _shareDish(Dish dish) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final email = await showDialog<String>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(l10n.screensCloudDishesShareTitle),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.screensCloudDishesShareHint,
                prefixIcon: const Icon(AppIcons.mail),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  l10n.componentsChatBotProfileCustomizationDialogCancel,
                ),
              ),
              TextButton(
                onPressed:
                    () => Navigator.of(context).pop(controller.text.trim()),
                child: Text(l10n.screensCloudDishesShareAction),
              ),
            ],
          ),
    );
    controller.dispose();
    if (email == null || email.isEmpty || !mounted) return;
    setState(() => _busy.add(dish.id));
    try {
      await _service.shareCloudDish(dish.id, email);
      await _reloadCloud();
    } catch (error) {
      _showMessage(l10n.screensCloudDishesUnshareFailed);
    } finally {
      if (mounted) setState(() => _busy.remove(dish.id));
    }
  }

  Future<void> _unshareDish(Dish dish, String email) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy.add(dish.id));
    try {
      await _service.unshareCloudDish(dish.id, email);
      await _reloadCloud();
    } catch (error) {
      _showMessage(l10n.screensCloudDishesUnshareFailed);
    } finally {
      if (mounted) setState(() => _busy.remove(dish.id));
    }
  }

  Future<void> _saveSharedLocal(CloudDish shared) async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final copy = shared.dish.copyWith(
      id: const Uuid().v4(),
      createdAt: now,
      updatedAt: now,
      imageUrl: null,
    );
    try {
      await _dishService.saveDish(copy);
      final local = await _dishService.getAllDishes();
      var cloud = _cloud;
      if (_syncEnabled &&
          _accountEmail != null &&
          _uploadDecision == CloudUploadDecision.allowed) {
        try {
          cloud = await _service.syncAllDishes(local);
        } catch (_) {
          // The dish is saved locally; the next sync or refresh retries.
        }
      }
      if (!mounted) return;
      setState(() {
        _local = local;
        _cloud = cloud;
      });
      _showMessage(l10n.screensCloudDishesImported);
    } catch (error) {
      _showMessage(l10n.screensCloudDishesImportFailed);
    }
  }

  Future<void> _openAccount() async {
    await context.push('/settings/account');
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screensCloudDishesTitle.toUpperCase())),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (!_signedIn) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AppIcons.lock,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.screensCloudDishesLoginRequired,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _openAccount,
                icon: const Icon(AppIcons.login),
                label: Text(l10n.screensCloudDishesOpenAccount),
              ),
            ],
          ),
        ),
      );
    }
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(l10n.screensCloudDishesSyncTitle),
                  subtitle: Text(l10n.screensCloudDishesSyncSubtitle),
                  value: _syncEnabled,
                  onChanged: _busySync ? null : _toggleSyncAll,
                ),
                if (_uploadDecision != CloudUploadDecision.allowed)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _uploadDecision == CloudUploadDecision.offline
                            ? l10n.screensCloudDishesOffline
                            : l10n.screensCloudDishesWaitingForWifi,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.tertiary,
                        ),
                      ),
                    ),
                  ),
                if (_busySync)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LinearProgressIndicator(),
                        const SizedBox(height: 6),
                        Text(
                          l10n.screensCloudDishesSyncing,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_syncEnabled &&
                    !_busySync &&
                    _uploadDecision == CloudUploadDecision.allowed)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.screensCloudDishesSynced(_cloud.own.length),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(l10n.screensCloudDishesMobileData),
                  subtitle: Text(l10n.screensCloudDishesMobileDataSubtitle),
                  value: _allowMobileData,
                  onChanged: _busySync ? null : _toggleMobileData,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.screensCloudDishesDescription),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 16),
          Text(
            l10n.screensCloudDishesYourDishes,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (_local.isEmpty)
            Text(
              l10n.screensCloudDishesNoLocal,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ..._local.map(_buildLocalDish),
          const SizedBox(height: 20),
          Text(
            l10n.screensCloudDishesSharedWithYou,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (_cloud.sharedWithMe.isEmpty)
            Text(
              l10n.screensCloudDishesNoShared,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ..._cloud.sharedWithMe.map(_buildSharedDish),
        ],
      ),
    );
  }

  Widget _buildLocalDish(Dish dish) {
    final l10n = AppLocalizations.of(context);
    final saved = _ownCopy(dish.id);
    final busy = _busy.contains(dish.id);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text(dish.name),
            subtitle: Text(
              _syncEnabled &&
                      saved != null &&
                      _uploadDecision == CloudUploadDecision.allowed
                  ? l10n.screensCloudDishesSavedOnline
                  : l10n.screensCloudDishesLocalOnly,
            ),
          ),
          if (_syncEnabled &&
              saved != null &&
              _uploadDecision == CloudUploadDecision.allowed)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (saved.sharedWith.isNotEmpty)
                    Text(
                      l10n.screensCloudDishesSharedWith(
                        saved.sharedWith.join(', '),
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  Wrap(
                    spacing: 4,
                    children: [
                      TextButton.icon(
                        onPressed: busy ? null : () => _shareDish(dish),
                        icon: const Icon(AppIcons.personAdd, size: 18),
                        label: Text(l10n.screensCloudDishesShare),
                      ),
                      for (final email in saved.sharedWith)
                        Chip(
                          label: Text(email),
                          onDeleted:
                              busy ? null : () => _unshareDish(dish, email),
                          deleteButtonTooltipMessage:
                              l10n.screensCloudDishesRemove,
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSharedDish(CloudDish shared) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        title: Text(shared.dish.name),
        subtitle: Text(
          shared.ownerEmail == null || shared.ownerEmail!.isEmpty
              ? l10n.screensCloudDishesSharedWithYou
              : l10n.screensCloudDishesSharedBy(shared.ownerEmail!),
        ),
        trailing: OutlinedButton(
          onPressed: () => _saveSharedLocal(shared),
          child: Text(l10n.screensCloudDishesSaveLocalCopy),
        ),
      ),
    );
  }
}
