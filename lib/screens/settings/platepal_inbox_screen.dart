import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../services/account/platepal_account_service.dart';
import '../../services/ai/dish_nutrition_estimator.dart';
import '../../services/data/dish_import_draft.dart';
import '../dish_create_screen.dart';

/// Plates sent from PlatePal. "Add as dish" opens the normal dish form,
/// prefilled and unsaved, with the optional AI nutrition estimate; the item
/// leaves the inbox once the dish is saved.
class PlatePalInboxScreen extends StatefulWidget {
  const PlatePalInboxScreen({
    super.key,
    this.accountService,
    this.nutritionEstimator,
  });

  final PlatePalAccountService? accountService;
  final DishNutritionEstimator? nutritionEstimator;

  @override
  State<PlatePalInboxScreen> createState() => _PlatePalInboxScreenState();
}

class _PlatePalInboxScreenState extends State<PlatePalInboxScreen> {
  late final PlatePalAccountService _service =
      widget.accountService ?? PlatePalAccountService();
  List<PlatePalInboxItem>? _items;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await _service.inboxList();
      if (!mounted) return;
      setState(() {
        _items = items;
        _failed = false;
      });
    } on PlatePalAccountException {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  Future<void> _remove(PlatePalInboxItem item) async {
    try {
      await _service.inboxDelete(item.id);
    } on PlatePalAccountException {
      return;
    }
    if (!mounted) return;
    setState(() => _items = _items?.where((i) => i.id != item.id).toList());
  }

  void _add(PlatePalInboxItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (context) => DishCreateScreenAdvanced(
              importedDraft: DishImportDraft.namesOnly(
                name: item.name,
                description: item.description,
                ingredientNames: item.ingredients,
                source: 'inbox',
              ),
              nutritionEstimator: widget.nutritionEstimator,
              onDishCreated: (_) => _remove(item),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screensPlatePalInboxTitle)),
      body:
          _failed
              ? Center(
                child: FilledButton(
                  onPressed: _load,
                  child: Text(l10n.screensPlatePalLinkCheckAgain),
                ),
              )
              : items == null
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.screensPlatePalInboxEmpty,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            [
                              item.role == 'hosted'
                                  ? l10n.screensPlatePalInboxHosted
                                  : l10n.screensPlatePalInboxJoined,
                              if (item.plateDate != null) item.plateDate!,
                            ].join(' \u00b7 '),
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Chip(
                            label: Text(
                              l10n.screensPlatePalInboxNutritionMissing,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              FilledButton(
                                onPressed: () => _add(item),
                                child: Text(l10n.screensPlatePalInboxLog),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () => _remove(item),
                                child: Text(l10n.screensPlatePalInboxRemove),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
