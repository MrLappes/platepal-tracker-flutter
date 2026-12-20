import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../components/meal_plan/meal_plan_sheets.dart';
import '../models/dish.dart';
import '../models/meal_plan.dart';
import '../models/meal_type.dart';
import '../models/user_profile.dart';
import '../services/storage/dish_service.dart';
import '../services/storage/meal_plan_service.dart';
import '../services/storage/user_profile_service.dart';
import '../services/user_session_service.dart';
import '../themes/app_icons.dart';
import '../utils/number_parsing.dart';
import '../widgets/brand/tilli.dart';

/// Loads the user's daily targets, null without a profile.
typedef TargetsLoader = Future<FitnessGoals?> Function();

Future<FitnessGoals?> _loadCurrentTargets() async {
  final prefs = await SharedPreferences.getInstance();
  final userId = UserSessionService(prefs).getCurrentUserId();
  return (await UserProfileService().getUserProfile(userId))?.goals;
}

/// Weekly meal plan: days of one week with planned dishes and free-text
/// entries per meal, planned energy and macros per day next to the user's
/// targets (described, never graded), and "Log this" to turn an item into
/// a diary entry. Stored only on this device.
class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({
    super.key,
    this.mealPlanService,
    this.dishService,
    this.loadTargets,
    this.now,
  });

  final MealPlanService? mealPlanService;
  final DishService? dishService;
  final TargetsLoader? loadTargets;

  /// Clock for tests.
  final DateTime Function()? now;

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  late final DishService _dishes = widget.dishService ?? DishService();
  late final MealPlanService _plans =
      widget.mealPlanService ?? MealPlanService(dishService: _dishes);

  DateTime? _weekStart;
  int? _firstDayOfWeek;
  List<MealPlanItem> _items = const [];
  Map<String, Dish> _dishById = const {};
  FitnessGoals? _targets;
  bool _loading = true;
  bool _failed = false;
  int _request = 0;

  DateTime get _now => widget.now?.call() ?? DateTime.now();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    if (firstDay == _firstDayOfWeek) return;
    _firstDayOfWeek = firstDay;
    _weekStart = weekStartFor(_weekStart ?? _now, firstDay);
    _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final items = await _plans.itemsInRange(_weekStart!);
      final dishes = <String, Dish>{};
      for (final id in {
        for (final item in items)
          if (item.dishId != null) item.dishId!,
      }) {
        final dish = await _dishes.getDishById(id);
        if (dish != null) dishes[id] = dish;
      }
      FitnessGoals? targets;
      try {
        targets = await (widget.loadTargets ?? _loadCurrentTargets)();
      } catch (error) {
        debugPrint('Meal plan targets unavailable: ${error.runtimeType}');
      }
      if (!mounted || request != _request) return;
      setState(() {
        _items = items;
        _dishById = dishes;
        _targets = targets;
        _loading = false;
      });
    } catch (error) {
      debugPrint('Loading the meal plan failed: ${error.runtimeType}');
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _shiftWeek(int weeks) {
    final start = _weekStart!;
    _weekStart = DateTime(start.year, start.month, start.day + 7 * weeks);
    _load();
  }

  void _goToThisWeek() {
    _weekStart = weekStartFor(_now, _firstDayOfWeek!);
    _load();
  }

  bool get _isThisWeek =>
      _weekStart == weekStartFor(_now, _firstDayOfWeek ?? 1);

  String _dayLabel(DateTime day) =>
      DateFormat.EEEE(Localizations.localeOf(context).toString()).format(day);

  String _rangeLabel() {
    final locale = Localizations.localeOf(context).toString();
    final start = _weekStart!;
    final end = DateTime(start.year, start.month, start.day + 6);
    return AppLocalizations.of(context).screensMealPlanWeekRange(
      DateFormat.MMMd(locale).format(start),
      DateFormat.yMMMd(locale).format(end),
    );
  }

  void _snack(String text, {bool error = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: error ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    try {
      await action();
    } on StateError {
      if (mounted) {
        _snack(
          l10n.screensMealPlanSlotFull(MealPlanService.maxItemsPerSlot),
          error: true,
        );
      }
    } catch (error) {
      debugPrint('Meal plan action failed: ${error.runtimeType}');
      if (mounted) _snack(l10n.screensMealPlanError, error: true);
    }
    if (mounted) await _load();
  }

  Future<void> _add(DateTime day) async {
    List<Dish> dishes = const [];
    try {
      dishes = await _dishes.getAllDishes();
    } catch (error) {
      debugPrint('Loading dishes for the plan failed: ${error.runtimeType}');
    }
    if (!mounted) return;
    final result = await showModalBottomSheet<MealPlanAddResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => MealPlanAddSheet(
            day: day,
            dishes: dishes..sort((a, b) => a.name.compareTo(b.name)),
            initialMealType: defaultMealTypeForTime(_now).name,
          ),
    );
    if (result == null || !mounted) return;
    await _run(() async {
      final dish = result.dish;
      if (dish != null) {
        await _plans.addDish(
          dish: dish,
          date: day,
          mealType: result.mealType,
          servings: result.servings,
        );
      } else {
        await _plans.addFreeText(
          name: result.name!,
          date: day,
          mealType: result.mealType,
          servings: result.servings,
          nutritionPerServing: result.nutritionPerServing,
        );
      }
    });
  }

  Future<void> _log(MealPlanItem item) async {
    final l10n = AppLocalizations.of(context);
    NutritionInfo? values;
    final hasValues =
        _dishById.containsKey(item.dishId) || item.nutritionPerServing != null;
    if (!hasValues) {
      values = await showMealPlanValuesDialog(context, item.name);
      if (values == null || !mounted) return;
    }
    try {
      await _plans.logItem(item, now: _now, nutritionPerServing: values);
      if (mounted) _snack(l10n.screensMealPlanLoggedFor(_dayLabel(item.date)));
    } catch (error) {
      debugPrint('Logging a planned item failed: ${error.runtimeType}');
      if (mounted) _snack(l10n.screensMealPlanError, error: true);
    }
    if (mounted) await _load();
  }

  Future<void> _move(MealPlanItem item) async {
    final result = await showModalBottomSheet<MealPlanMoveResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MealPlanMoveSheet(item: item, weekStart: _weekStart!),
    );
    if (result == null || !mounted) return;
    if (result.date == item.date && result.mealType == item.mealType) return;
    await _run(
      () => _plans.moveItem(item, date: result.date, mealType: result.mealType),
    );
  }

  Future<void> _changeServings(MealPlanItem item) async {
    final servings = await showMealPlanServingsDialog(context, item.servings);
    if (servings == null || !mounted) return;
    await _run(() => _plans.updateServings(item, servings));
  }

  Future<void> _copyLastWeek() async {
    final l10n = AppLocalizations.of(context);
    final start = _weekStart!;
    await _run(() async {
      final copied = await _plans.copyWeek(
        fromWeekStart: DateTime(start.year, start.month, start.day - 7),
        toWeekStart: start,
      );
      if (mounted) _snack(l10n.screensMealPlanCopied(copied));
    });
  }

  Future<void> _clearWeek() async {
    final l10n = AppLocalizations.of(context);
    // A data-loss confirmation: plain, no mascot.
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            icon: const Icon(AppIcons.warning),
            title: Text(l10n.screensMealPlanClearWeekTitle),
            content: Text(l10n.screensMealPlanClearWeekBody(_rangeLabel())),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.screensMealPlanCancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.screensMealPlanClearWeekConfirm),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() => _plans.clearWeek(_weekStart!));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.screensMealPlanTitle.toUpperCase()} //'),
        actions: [
          PopupMenuButton<String>(
            tooltip: MaterialLocalizations.of(context).showMenuTooltip,
            icon: const Icon(AppIcons.moreVert),
            onSelected: (value) {
              if (value == 'copy') _copyLastWeek();
              if (value == 'clear') _clearWeek();
            },
            itemBuilder:
                (context) => [
                  PopupMenuItem(
                    value: 'copy',
                    child: ListTile(
                      leading: const Icon(AppIcons.copy),
                      title: Text(l10n.screensMealPlanCopyLastWeek),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'clear',
                    enabled: _items.isNotEmpty,
                    child: ListTile(
                      leading: const Icon(AppIcons.clearAll),
                      title: Text(l10n.screensMealPlanClearWeek),
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: Column(
        children: [
          _weekHeader(context, l10n),
          Expanded(child: _body(context, l10n)),
        ],
      ),
    );
  }

  Widget _weekHeader(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.screensMealPlanPreviousWeek,
            onPressed: () => _shiftWeek(-1),
            icon: const Icon(AppIcons.chevronLeft),
          ),
          Expanded(
            child: Column(
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    _rangeLabel(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (!_isThisWeek)
                  TextButton(
                    onPressed: _goToThisWeek,
                    child: Text(l10n.screensMealPlanThisWeek),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.screensMealPlanNextWeek,
            onPressed: () => _shiftWeek(1),
            icon: const Icon(AppIcons.chevronRight),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n) {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.screensMealPlanError),
            TextButton(
              onPressed: _load,
              child: Text(l10n.componentsSharedErrorDisplayRetry),
            ),
          ],
        ),
      );
    }
    final theme = Theme.of(context);
    final start = _weekStart!;
    final totals = plannedTotalsByDay(_items, dishes: _dishById);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          if (_items.isEmpty) _emptyHeader(context, l10n),
          for (var i = 0; i < 7; i++)
            _dayCard(
              context,
              l10n,
              DateTime(start.year, start.month, start.day + i),
              totals,
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                AppIcons.lock,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.screensMealPlanLocalNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyHeader(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          const Tilli(pose: TilliPose.sleepy, size: 96),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.screensMealPlanEmptyTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.screensMealPlanEmptyBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: () => context.push('/chat'),
                  icon: const Icon(AppIcons.chat),
                  label: Text(l10n.screensMealPlanAskChat),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayCard(
    BuildContext context,
    AppLocalizations l10n,
    DateTime day,
    Map<String, PlannedDayTotals> totals,
  ) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final items = _items.where((i) => i.date == day).toList();
    final dayTotals = totals[MealPlanItem.dateKeyOf(day)];
    final isToday = MealPlanItem.dayOf(_now) == day;
    final dayName = _dayLabel(day);
    return Container(
      key: ValueKey('plan-day-${MealPlanItem.dateKeyOf(day)}'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color:
              isToday
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    DateFormat.MMMEd(locale).format(day).toUpperCase(),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color:
                          isToday
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.screensMealPlanAddTo(dayName),
                onPressed: () => _add(day),
                icon: Icon(AppIcons.add, color: theme.colorScheme.primary),
              ),
            ],
          ),
          if (dayTotals != null) ..._totals(context, l10n, dayTotals),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 8),
              child: Text(
                l10n.screensMealPlanNothingThisDay,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final type in MealType.values)
            ..._mealSection(
              context,
              l10n,
              type,
              items.where((i) => i.mealType == type.name).toList(),
            ),
        ],
      ),
    );
  }

  List<Widget> _totals(
    BuildContext context,
    AppLocalizations l10n,
    PlannedDayTotals totals,
  ) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    String g(double v) => formatDecimal(v, locale, fractionDigits: 0);
    final n = totals.nutrition;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final target = _targets?.targetCalories;
    final hasValues = totals.itemCount > totals.itemsWithoutNutrition;
    String? comparison;
    if (target != null && target > 0 && hasValues) {
      final diff = n.calories - target;
      // Within 2 % counts as matching; over and under read the same.
      if (diff.abs() <= target * 0.02) {
        comparison = l10n.screensMealPlanOnTarget(g(target));
      } else if (diff < 0) {
        comparison = l10n.screensMealPlanUnderTarget(g(-diff), g(target));
      } else {
        comparison = l10n.screensMealPlanOverTarget(g(diff), g(target));
      }
    }
    return [
      if (hasValues)
        Semantics(
          label: l10n.screensMealPlanPlannedSemantics(
            g(n.calories),
            g(n.protein),
            g(n.carbs),
            g(n.fat),
          ),
          excludeSemantics: true,
          child: Text(
            l10n.screensMealPlanPlanned(
              g(n.calories),
              g(n.protein),
              g(n.carbs),
              g(n.fat),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      if (comparison != null) Text(comparison, style: muted),
      if (totals.itemsWithoutNutrition > 0)
        Text(
          l10n.screensMealPlanWithoutValues(totals.itemsWithoutNutrition),
          style: muted,
        ),
    ];
  }

  List<Widget> _mealSection(
    BuildContext context,
    AppLocalizations l10n,
    MealType type,
    List<MealPlanItem> items,
  ) {
    if (items.isEmpty) return const [];
    final theme = Theme.of(context);
    return [
      Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 2),
        child: Text(
          type.localizedDisplayName(l10n).toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      for (final item in items) _itemRow(context, l10n, item),
    ];
  }

  Widget _itemRow(
    BuildContext context,
    AppLocalizations l10n,
    MealPlanItem item,
  ) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dish = _dishById[item.dishId];
    final perServing = dish?.nutritionPerServing ?? item.nutritionPerServing;
    final details = [
      if (item.servings != 1)
        l10n.screensMealPlanServings(formatAmount(item.servings, locale)),
      perServing == null
          ? l10n.screensMealPlanNoValues
          : l10n.screensMealPlanItemKcal(
            formatDecimal(
              perServing.calories * item.servings,
              locale,
              fractionDigits: 0,
            ),
          ),
      if (item.dishId != null && dish == null) l10n.screensMealPlanDishDeleted,
    ].join(' · ');
    final badges = [
      if (item.source == MealPlanSource.ai)
        (AppIcons.sparkles, l10n.screensMealPlanAiBadge),
      if (item.isLogged) (AppIcons.check, l10n.screensMealPlanLoggedBadge),
    ];
    return Row(
      key: ValueKey('plan-item-${item.id}'),
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dish?.name ?? item.name, style: theme.textTheme.bodyLarge),
                Text(
                  details,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (badges.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final (icon, label) in badges)
                          _badge(theme, icon, label),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        PopupMenuButton<String>(
          tooltip: l10n.screensMealPlanItemActions(item.name),
          icon: const Icon(AppIcons.moreVert, size: 20),
          onSelected: (value) {
            switch (value) {
              case 'log':
                _log(item);
              case 'move':
                _move(item);
              case 'servings':
                _changeServings(item);
              case 'remove':
                _run(() => _plans.deleteItem(item.id));
            }
          },
          itemBuilder:
              (context) => [
                PopupMenuItem(
                  value: 'log',
                  child: Text(
                    item.isLogged
                        ? l10n.screensMealPlanLogAgain
                        : l10n.screensMealPlanLogThis,
                  ),
                ),
                PopupMenuItem(
                  value: 'move',
                  child: Text(l10n.screensMealPlanMove),
                ),
                PopupMenuItem(
                  value: 'servings',
                  child: Text(l10n.screensMealPlanChangeServings),
                ),
                PopupMenuItem(
                  value: 'remove',
                  child: Text(l10n.screensMealPlanRemove),
                ),
              ],
        ),
      ],
    );
  }

  Widget _badge(ThemeData theme, IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(2),
      border: Border.all(color: theme.colorScheme.outline),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
