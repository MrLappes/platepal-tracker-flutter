import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

import '../../services/habits/streak.dart';

/// The logging streak as a quiet line in the calendar header. Shows nothing
/// before the first entry; after a run ends it shows a neutral "fresh start"
/// instead of a zero.
class StreakChip extends StatelessWidget {
  const StreakChip({super.key, required this.summary, required this.onTap});

  final StreakSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (!summary.hasHistory) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final text =
        summary.days > 0
            ? l10n.componentsHabitsStreakDays(summary.days)
            : l10n.componentsHabitsStreakFreshStart;
    return Semantics(
      button: true,
      label: '${l10n.componentsHabitsStreakSheetTitle}: $text',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(AppIcons.calendarCheck, size: 16, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    text,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: color,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Explains the streak, shows the month count and lets the user mark
/// [day] as a rest day.
Future<void> showStreakSheet(
  BuildContext context, {
  required StreakSummary summary,
  required int graceDaysPerWeek,
  required DateTime day,
  required bool isRestDay,
  required Future<void> Function(bool) onRestDayChanged,
  required VoidCallback onOpenSettings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder:
        (_) => _StreakSheet(
          summary: summary,
          graceDaysPerWeek: graceDaysPerWeek,
          day: day,
          isRestDay: isRestDay,
          onRestDayChanged: onRestDayChanged,
          onOpenSettings: onOpenSettings,
        ),
  );
}

class _StreakSheet extends StatefulWidget {
  const _StreakSheet({
    required this.summary,
    required this.graceDaysPerWeek,
    required this.day,
    required this.isRestDay,
    required this.onRestDayChanged,
    required this.onOpenSettings,
  });

  final StreakSummary summary;
  final int graceDaysPerWeek;
  final DateTime day;
  final bool isRestDay;
  final Future<void> Function(bool) onRestDayChanged;
  final VoidCallback onOpenSettings;

  @override
  State<_StreakSheet> createState() => _StreakSheetState();
}

class _StreakSheetState extends State<_StreakSheet> {
  late bool _isRestDay = widget.isRestDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final summary = widget.summary;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.componentsHabitsStreakSheetTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              summary.days > 0
                  ? l10n.componentsHabitsStreakDays(summary.days)
                  : l10n.componentsHabitsStreakFreshStart,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.componentsHabitsStreakMonth(summary.loggedThisMonth),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.componentsHabitsStreakExplainer(widget.graceDaysPerWeek),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.componentsHabitsRestDayFor(
                  DateFormat.MMMMd(locale).format(widget.day),
                ),
              ),
              subtitle: Text(l10n.componentsHabitsRestDayDescription),
              value: _isRestDay,
              onChanged: (value) async {
                setState(() => _isRestDay = value);
                await widget.onRestDayChanged(value);
              },
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onOpenSettings();
                },
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const Icon(AppIcons.settings, size: 18),
                label: Text(l10n.screensHabitsTitle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
