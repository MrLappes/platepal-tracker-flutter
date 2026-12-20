import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../models/dish.dart';
import '../../models/meal_plan.dart';
import '../../models/meal_type.dart';
import '../../services/chat/meal_plan_proposal.dart';
import '../../services/storage/dish_service.dart';
import '../../services/storage/meal_plan_service.dart';
import '../../themes/app_icons.dart';
import '../../utils/number_parsing.dart';

/// Status values stored in chat message metadata.
const String mealPlanProposalSaved = 'saved';
const String mealPlanProposalDismissed = 'dismissed';

/// Review card for a `propose_meal_plan` proposal of the chat agent. The
/// user picks the week, removes what they don't want and adds the rest to
/// the local meal plan; nothing is saved before that tap.
///
/// AI disclosure: no mascot here ("cute stops at safety").
class MealPlanProposalCard extends StatefulWidget {
  const MealPlanProposalCard({
    super.key,
    required this.proposal,
    this.status,
    this.onStatusChanged,
    this.onOpenPlan,
    this.dishService,
    this.mealPlanService,
    this.now,
  });

  /// The stored proposal JSON; `{'error': ...}` for a rejected tool call.
  final Map<String, dynamic> proposal;
  final String? status;
  final ValueChanged<String>? onStatusChanged;
  final VoidCallback? onOpenPlan;
  final DishService? dishService;
  final MealPlanService? mealPlanService;

  /// Clock for tests.
  final DateTime Function()? now;

  @override
  State<MealPlanProposalCard> createState() => _MealPlanProposalCardState();
}

class _MealPlanProposalCardState extends State<MealPlanProposalCard> {
  late final DishService _dishService = widget.dishService ?? DishService();
  late final MealPlanService _plans =
      widget.mealPlanService ?? MealPlanService(dishService: _dishService);
  MealPlanProposal? _proposal;
  late String? _status = widget.status;
  final Set<int> _removed = {};

  /// 0 = this week, 1 = next week.
  int _weekOffset = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    try {
      _proposal = MealPlanProposal.fromJson(widget.proposal);
    } on MealPlanProposalException {
      _proposal = null;
    } on TypeError {
      _proposal = null;
    }
  }

  DateTime get _now => widget.now?.call() ?? DateTime.now();

  DateTime _weekStart(BuildContext context) {
    final start = weekStartFor(
      _now,
      MaterialLocalizations.of(context).firstDayOfWeekIndex,
    );
    return DateTime(start.year, start.month, start.day + 7 * _weekOffset);
  }

  void _setStatus(String status) {
    setState(() => _status = status);
    widget.onStatusChanged?.call(status);
  }

  Future<void> _save() async {
    final proposal = _proposal!;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final weekStart = _weekStart(context);
    setState(() => _busy = true);
    try {
      // Only ids of dishes that really exist are kept.
      final dishes = <String, Dish>{};
      for (final id in {
        for (final entry in proposal.entries)
          if (entry.dishId != null) entry.dishId!,
      }) {
        final dish = await _dishService.getDishById(id);
        if (dish != null) dishes[id] = dish;
      }
      await _plans.addAll(
        proposal.toItems(weekStart, removed: _removed, dishes: dishes),
      );
      if (!mounted) return;
      _setStatus(mealPlanProposalSaved);
    } catch (error) {
      debugPrint('Saving a plan proposal failed: ${error.runtimeType}');
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.screensMealPlanError),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final proposal = _proposal;
    return Container(
      key: const ValueKey('meal-plan-proposal'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.4),
        ),
      ),
      child:
          proposal == null
              ? _line(
                theme,
                AppIcons.info,
                l10n.componentsChatMealPlanProposalInvalid,
                color: theme.colorScheme.error,
              )
              : _content(theme, l10n, proposal),
    );
  }

  Widget _content(
    ThemeData theme,
    AppLocalizations l10n,
    MealPlanProposal proposal,
  ) {
    final resolved = _status != null;
    final remaining = proposal.entries.length - _removed.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              AppIcons.calendarCheck,
              size: 20,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.componentsChatMealPlanProposalTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.componentsChatMealPlanProposalAiNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (!resolved) ...[
          const SizedBox(height: 12),
          Text(
            l10n.componentsChatMealPlanProposalWeek,
            style: theme.textTheme.labelMedium,
          ),
          const SizedBox(height: 4),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(
                value: 0,
                label: Text(l10n.screensMealPlanThisWeek),
              ),
              ButtonSegment(
                value: 1,
                label: Text(l10n.screensMealPlanNextWeek),
              ),
            ],
            selected: {_weekOffset},
            showSelectedIcon: false,
            onSelectionChanged:
                _busy ? null : (s) => setState(() => _weekOffset = s.first),
          ),
        ],
        const SizedBox(height: 8),
        ..._days(theme, l10n, proposal, editable: !resolved),
        const SizedBox(height: 8),
        if (_status == mealPlanProposalSaved)
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              _line(
                theme,
                AppIcons.checkCircleFilled,
                l10n.componentsChatMealPlanProposalSaved,
              ),
              if (widget.onOpenPlan != null)
                TextButton(
                  onPressed: widget.onOpenPlan,
                  child: Text(l10n.componentsChatMealPlanProposalOpenPlan),
                ),
            ],
          )
        else if (_status == mealPlanProposalDismissed)
          _line(
            theme,
            AppIcons.block,
            l10n.componentsChatMealPlanProposalDismissed,
          )
        else
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton(
                onPressed:
                    _busy ? null : () => _setStatus(mealPlanProposalDismissed),
                child: Text(l10n.componentsChatMealPlanProposalDismiss),
              ),
              FilledButton(
                onPressed: _busy || remaining == 0 ? null : _save,
                child: Text(l10n.componentsChatMealPlanProposalSave(remaining)),
              ),
            ],
          ),
      ],
    );
  }

  List<Widget> _days(
    ThemeData theme,
    AppLocalizations l10n,
    MealPlanProposal proposal, {
    required bool editable,
  }) {
    final locale = Localizations.localeOf(context).toString();
    final weekStart = _weekStart(context);
    final widgets = <Widget>[];
    for (var day = 1; day <= 7; day++) {
      final entries = [
        for (final (index, entry) in proposal.entries.indexed)
          if (entry.day == day && !_removed.contains(index)) (index, entry),
      ]..sort(
        (a, b) => MealType.values
            .indexWhere((t) => t.name == a.$2.mealType)
            .compareTo(
              MealType.values.indexWhere((t) => t.name == b.$2.mealType),
            ),
      );
      if (entries.isEmpty) continue;
      final date = DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day + day - 1,
      );
      final kcal = entries.fold<double>(
        0,
        (sum, e) =>
            sum + (e.$2.nutritionPerServing?.calories ?? 0) * e.$2.servings,
      );
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat.MMMEd(locale).format(date).toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              if (kcal > 0)
                Text(
                  l10n.componentsChatMealPlanProposalDayTotal(
                    formatDecimal(kcal, locale, fractionDigits: 0),
                  ),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ),
      );
      for (final (index, entry) in entries) {
        widgets.add(_entryRow(theme, l10n, locale, index, entry, editable));
      }
    }
    return widgets;
  }

  Widget _entryRow(
    ThemeData theme,
    AppLocalizations l10n,
    String locale,
    int index,
    MealPlanProposalEntry entry,
    bool editable,
  ) {
    final meal = MealType.fromString(entry.mealType).localizedDisplayName(l10n);
    final kcal = entry.nutritionPerServing?.calories;
    final details = [
      meal,
      if (entry.servings != 1)
        l10n.screensMealPlanServings(formatAmount(entry.servings, locale)),
      if (kcal != null)
        l10n.screensMealPlanItemKcal(
          formatDecimal(kcal * entry.servings, locale, fractionDigits: 0),
        ),
    ].join(' · ');
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.name, style: theme.textTheme.bodyMedium),
                Text(
                  details,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (editable)
          IconButton(
            tooltip: l10n.componentsChatMealPlanProposalRemove(entry.name),
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(AppIcons.close, size: 18),
            onPressed: _busy ? null : () => setState(() => _removed.add(index)),
          ),
      ],
    );
  }

  Widget _line(ThemeData theme, IconData icon, String text, {Color? color}) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: color ?? theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      );
}
