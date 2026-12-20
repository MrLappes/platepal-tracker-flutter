import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

import '../../components/habits/water_dialogs.dart';
import '../../services/habits/habit_settings.dart';
import '../../utils/water_units.dart';
import '../water_screen.dart' show loadProfileForWater;

/// Water goal, the logging streak and the goal celebration.
class HabitsSettingsScreen extends StatefulWidget {
  const HabitsSettingsScreen({super.key});

  @override
  State<HabitsSettingsScreen> createState() => _HabitsSettingsScreenState();
}

class _HabitsSettingsScreenState extends State<HabitsSettingsScreen> {
  HabitSettings? _settings;
  WaterUnit _unit = WaterUnit.ml;
  double? _weightKg;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final settings = await HabitSettings.load();
    final profile = await loadProfileForWater();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _unit = WaterUnit.fromPreferredUnit(profile?.preferredUnit);
      _weightKg = profile?.weight;
    });
  }

  /// Applies [change] to the latest settings, so quick successive taps do
  /// not undo each other.
  Future<void> _update(HabitSettings Function(HabitSettings) change) async {
    final current = _settings;
    if (current == null) return;
    final updated = change(current);
    setState(() => _settings = updated);
    await updated.save();
  }

  Future<void> _editGoal(HabitSettings settings) async {
    final goal = await showWaterGoalDialog(
      context,
      unit: _unit,
      currentMl: settings.waterGoalMl,
      suggestedMl: HabitSettings.suggestedWaterGoalMl(_weightKg),
    );
    if (goal == null || !mounted) return;
    await _update((s) => s.copyWith(waterGoalMl: goal));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = _settings;
    final locale = Localizations.localeOf(context).toString();
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    Widget section(IconData icon, String title, List<Widget> children) {
      return Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    title.toUpperCase(),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.screensHabitsTitle)),
      body:
          settings == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  section(AppIcons.glass, l10n.componentsHabitsWaterTitle, [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.screensHabitsWaterGoalTitle),
                      subtitle: Text(
                        _unit.format(settings.waterGoalMl, locale: locale),
                      ),
                      trailing: const Icon(AppIcons.edit),
                      onTap: () => _editGoal(settings),
                    ),
                    Text(l10n.screensHabitsWaterGoalHint, style: muted),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.screensHabitsShowWaterCard),
                      value: settings.showWaterCard,
                      onChanged:
                          (v) => _update((s) => s.copyWith(showWaterCard: v)),
                    ),
                  ]),
                  section(
                    AppIcons.calendarCheck,
                    l10n.componentsHabitsStreakSheetTitle,
                    [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.screensHabitsStreaksEnabled),
                        subtitle: Text(
                          l10n.screensHabitsStreaksEnabledDescription,
                        ),
                        value: settings.streaksEnabled,
                        onChanged:
                            (v) =>
                                _update((s) => s.copyWith(streaksEnabled: v)),
                      ),
                      ListTile(
                        enabled: settings.streaksEnabled,
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.screensHabitsGraceDays),
                        subtitle: Text(l10n.screensHabitsGraceDaysDescription),
                      ),
                      SegmentedButton<int>(
                        segments: [
                          for (
                            var n = 0;
                            n <= HabitSettings.maxGraceDaysPerWeek;
                            n++
                          )
                            ButtonSegment<int>(
                              value: n,
                              label: Text(
                                NumberFormat.decimalPattern(locale).format(n),
                              ),
                            ),
                        ],
                        selected: {settings.graceDaysPerWeek},
                        showSelectedIcon: false,
                        onSelectionChanged:
                            settings.streaksEnabled
                                ? (selection) => _update(
                                  (s) => s.copyWith(
                                    graceDaysPerWeek: selection.first,
                                  ),
                                )
                                : null,
                      ),
                    ],
                  ),
                  section(
                    AppIcons.trophy,
                    l10n.screensHabitsCelebrationsTitle,
                    [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.screensHabitsCelebrationsEnabled),
                        subtitle: Text(
                          l10n.screensHabitsCelebrationsEnabledDescription,
                        ),
                        value: settings.celebrationsEnabled,
                        onChanged:
                            (v) => _update(
                              (s) => s.copyWith(celebrationsEnabled: v),
                            ),
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        AppIcons.lock,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.screensHabitsPrivacyNote,
                          style: muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
    );
  }
}
