import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../components/habits/water_actions.dart';
import '../components/habits/water_card.dart';
import '../components/habits/water_dialogs.dart';
import '../models/user_profile.dart';
import '../models/water_entry.dart';
import '../repositories/user_profile_repository.dart';
import '../services/habits/habit_settings.dart';
import '../services/habits/water_service.dart';
import '../services/user_session_service.dart';
import '../utils/water_units.dart';

/// Route of the water detail screen; `?date=yyyy-MM-dd` picks the day.
const waterRoute = '/water';

String waterRouteFor(DateTime day) =>
    '$waterRoute?date=${DateFormat('yyyy-MM-dd').format(day)}';

/// Loads the profile for the water unit and the goal suggestion; null when
/// there is none or it cannot be read.
Future<UserProfile?> loadProfileForWater() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return await UserProfileRepository(
      userSessionService: UserSessionService(prefs),
    ).getCurrentUserProfile();
  } catch (error) {
    debugPrint('Error loading profile for water: ${error.runtimeType}');
    return null;
  }
}

/// A day's water entries with edit and delete, quick add, the goal and the
/// last seven days.
class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key, this.date, this.waterService});

  final DateTime? date;
  final WaterService? waterService;

  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  late final WaterService _water = widget.waterService ?? WaterService();
  late final DateTime _day = () {
    final d = widget.date ?? DateTime.now();
    return DateTime(d.year, d.month, d.day);
  }();

  HabitSettings _settings = const HabitSettings();
  WaterUnit _unit = WaterUnit.ml;
  double? _weightKg;
  List<WaterEntry> _entries = const [];
  Map<DateTime, int> _week = const {};
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final settings = await HabitSettings.load();
      final profile = await loadProfileForWater();
      final entries = await _water.entriesForDate(_day);
      final week = await _water.dailyTotals(
        DateTime(_day.year, _day.month, _day.day - 6),
        DateTime(_day.year, _day.month, _day.day + 1),
      );
      if (!mounted) return;
      setState(() {
        _settings = settings;
        _unit = WaterUnit.fromPreferredUnit(profile?.preferredUnit);
        _weightKg = profile?.weight;
        _entries = entries;
        _week = week;
        _loading = false;
        _loadFailed = false;
      });
    } catch (error) {
      debugPrint('Error loading water: ${error.runtimeType}');
      if (mounted) {
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
      }
    }
  }

  int get _total => _entries.fold<int>(0, (sum, e) => sum + e.amountMl);

  Future<void> _add(int ml) => logWaterWithUndo(
    context,
    service: _water,
    amountMl: ml,
    day: _day,
    unit: _unit,
    onChanged: _load,
  );

  Future<void> _addCustom() async {
    final result = await showWaterAmountDialog(
      context,
      unit: _unit,
      initialTime: waterTimeFor(_day),
    );
    if (result == null || !mounted) return;
    await _add(result.amountMl);
  }

  Future<void> _edit(WaterEntry entry) async {
    final result = await showWaterAmountDialog(
      context,
      unit: _unit,
      initialTime: entry.loggedAt,
      initialMl: entry.amountMl,
      editTime: true,
    );
    if (result == null || !mounted) return;
    try {
      await _water.updateEntry(
        entry,
        amountMl: result.amountMl,
        loggedAt: result.loggedAt,
      );
    } catch (error) {
      debugPrint('Error editing water: ${error.runtimeType}');
      _showSaveFailed();
    }
    await _load();
  }

  Future<void> _delete(WaterEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _water.deleteEntry(entry);
    } catch (error) {
      debugPrint('Error deleting water: ${error.runtimeType}');
      _showSaveFailed();
      return;
    }
    await _load();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.screensWaterDeleted),
          action: SnackBarAction(
            label: l10n.componentsHabitsUndo,
            onPressed: () async {
              await _water.restoreEntry(entry);
              await _load();
            },
          ),
        ),
      );
  }

  void _showSaveFailed() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).componentsHabitsWaterSaveFailed,
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  Future<void> _editGoal() async {
    final goal = await showWaterGoalDialog(
      context,
      unit: _unit,
      currentMl: _settings.waterGoalMl,
      suggestedMl: HabitSettings.suggestedWaterGoalMl(_weightKg),
    );
    if (goal == null || !mounted) return;
    final updated = _settings.copyWith(waterGoalMl: goal);
    await updated.save();
    if (mounted) setState(() => _settings = updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.componentsHabitsWaterTitle),
        actions: [
          IconButton(
            tooltip: l10n.screensHabitsTitle,
            icon: const Icon(AppIcons.settings),
            onPressed: () async {
              await context.push('/settings/habits');
              if (mounted) await _load();
            },
          ),
        ],
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _loadFailed
              ? Center(
                child: TextButton(
                  onPressed: _load,
                  child: Text(l10n.componentsSharedErrorDisplayRetry),
                ),
              )
              : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    DateFormat.yMMMMEEEEd(locale).format(_day),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  WaterCard(
                    totalMl: _total,
                    goalMl: _settings.waterGoalMl,
                    unit: _unit,
                    onAdd: _add,
                    onCustom: _addCustom,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.screensWaterGoal(
                            _unit.format(_settings.waterGoalMl, locale: locale),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _editGoal,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: Text(l10n.screensWaterEditGoal),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SectionLabel(l10n.screensWaterEntries),
                  if (_entries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(l10n.screensWaterNoEntries),
                    )
                  else
                    for (final entry in _entries.reversed)
                      _EntryTile(
                        entry: entry,
                        unit: _unit,
                        onEdit: () => _edit(entry),
                        onDelete: () => _delete(entry),
                      ),
                  const SizedBox(height: 24),
                  _SectionLabel(l10n.screensWaterLast7Days),
                  const SizedBox(height: 8),
                  _WeekBars(
                    day: _day,
                    totals: _week,
                    goalMl: _settings.waterGoalMl,
                    unit: _unit,
                  ),
                ],
              ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w900,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.unit,
    required this.onEdit,
    required this.onDelete,
  });

  final WaterEntry entry;
  final WaterUnit unit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        AppIcons.glass,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(unit.format(entry.amountMl, locale: locale)),
      subtitle: Text(TimeOfDay.fromDateTime(entry.loggedAt).format(context)),
      onTap: onEdit,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.screensWaterEdit,
            icon: const Icon(AppIcons.edit),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: l10n.screensWaterDelete,
            icon: const Icon(AppIcons.trash),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

/// Seven bars, one per day; the same colour above and below the goal.
class _WeekBars extends StatelessWidget {
  const _WeekBars({
    required this.day,
    required this.totals,
    required this.goalMl,
    required this.unit,
  });

  final DateTime day;
  final Map<DateTime, int> totals;
  final int goalMl;
  final WaterUnit unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final days = [
      for (var i = 6; i >= 0; i--) DateTime(day.year, day.month, day.day - i),
    ];
    final maxMl = [
      goalMl,
      ...days.map((d) => totals[d] ?? 0),
    ].reduce((a, b) => a > b ? a : b);
    const barArea = 96.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final d in days)
          Expanded(
            child: Semantics(
              label: DateFormat.MMMEd(locale).format(d),
              value: unit.format(totals[d] ?? 0, locale: locale),
              excludeSemantics: true,
              child: Column(
                children: [
                  SizedBox(
                    height: barArea,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        widthFactor: 0.5,
                        heightFactor:
                            maxMl > 0
                                ? ((totals[d] ?? 0) / maxMl).clamp(0.02, 1.0)
                                : 0.02,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color:
                                (totals[d] ?? 0) > 0
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat.E(locale).format(d),
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Builds [WaterScreen] from the route's `date` query parameter.
Widget buildWaterRoute(BuildContext context, GoRouterState state) {
  final raw = state.uri.queryParameters['date'];
  final parsed = raw == null ? null : DateTime.tryParse(raw);
  return WaterScreen(date: parsed);
}
