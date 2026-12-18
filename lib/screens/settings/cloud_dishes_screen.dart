import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../../models/dish.dart';
import '../../services/account/platepal_account_service.dart';
import '../../services/storage/dish_service.dart';

class CloudDishesScreen extends StatefulWidget {
  const CloudDishesScreen({super.key, this.accountService, this.dishService});

  final PlatePalAccountService? accountService;
  final DishService? dishService;

  @override
  State<CloudDishesScreen> createState() => _CloudDishesScreenState();
}

class _CloudDishesScreenState extends State<CloudDishesScreen> {
  late final PlatePalAccountService _service;
  late final DishService _dishService;

  bool _loading = true;
  bool _signedIn = false;
  bool _syncEnabled = false;
  bool _busySync = false;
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
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final account = await _service.fetchAccount();
      if (!mounted) return;
      if (account == null) {
        setState(() {
          _signedIn = false;
          _accountEmail = null;
          _syncEnabled = false;
          _local = const [];
          _cloud = const CloudDishCollection(own: [], sharedWithMe: []);
        });
        return;
      }
      final local = await _dishService.getAllDishes();
      final syncEnabled = await _service.isCloudSyncEnabled(
        account.session.email,
      );
      CloudDishCollection cloud;
      var syncFailed = false;
      if (syncEnabled) {
        try {
          cloud = await _service.syncAllDishes(local);
        } catch (_) {
          cloud = await _service.listCloudDishes();
          syncFailed = true;
        }
      } else {
        cloud = await _service.listCloudDishes();
      }
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _signedIn = true;
        _accountEmail = account.session.email;
        _syncEnabled = syncEnabled;
        _local = local;
        _cloud = cloud;
        _error = syncFailed ? l10n.screensCloudDishesSyncFailed : null;
      });
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final signedIn = await _service
          .fetchAccount()
          .then((value) => value != null)
          .catchError((_) => false);
      if (!mounted) return;
      setState(() {
        _signedIn = signedIn;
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
      _busySync = true;
      _error = null;
    });
    try {
      if (enable) {
        final local = await _dishService.getAllDishes();
        final cloud = await _service.syncAllDishes(local);
        await _service.setCloudSyncEnabled(email, true);
        if (!mounted) return;
        setState(() {
          _syncEnabled = true;
          _local = local;
          _cloud = cloud;
        });
      } else {
        await _service.clearCloudDishes();
        await _service.setCloudSyncEnabled(email, false);
        final cloud = await _service.listCloudDishes();
        if (!mounted) return;
        setState(() {
          _syncEnabled = false;
          _cloud = cloud;
        });
      }
    } catch (error) {
      _showMessage(
        enable
            ? l10n.screensCloudDishesSyncFailed
            : l10n.screensCloudDishesClearFailed,
      );
    } finally {
      if (mounted) setState(() => _busySync = false);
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
                prefixIcon: const Icon(Icons.email_outlined),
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
      if (_syncEnabled && _accountEmail != null) {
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
                Icons.lock_outline,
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
                icon: const Icon(Icons.login),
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
                if (_syncEnabled && !_busySync)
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
              _syncEnabled && saved != null
                  ? l10n.screensCloudDishesSavedOnline
                  : l10n.screensCloudDishesLocalOnly,
            ),
          ),
          if (_syncEnabled && saved != null)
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
                        icon: const Icon(Icons.person_add_alt, size: 18),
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
