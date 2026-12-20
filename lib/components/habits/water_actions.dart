import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../models/water_entry.dart';
import '../../services/habits/water_service.dart';
import '../../utils/water_units.dart';
import '../modals/dish_log_modal.dart' show combineMealDateAndTime;

/// When water added for [day] is logged: now for today, else that day at the
/// current time of day (like the meal quick add).
DateTime waterTimeFor(DateTime day, {DateTime? now}) {
  final current = now ?? DateTime.now();
  if (day.year == current.year &&
      day.month == current.month &&
      day.day == current.day) {
    return current;
  }
  return combineMealDateAndTime(day, TimeOfDay.fromDateTime(current));
}

/// Logs [amountMl] for [day] and offers to undo it in a snack bar.
/// [onChanged] runs after the add and after an undo.
Future<WaterEntry?> logWaterWithUndo(
  BuildContext context, {
  required WaterService service,
  required int amountMl,
  required DateTime day,
  required WaterUnit unit,
  required VoidCallback onChanged,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final locale = Localizations.localeOf(context).toString();
  final errorColor = Theme.of(context).colorScheme.error;
  try {
    final entry = await service.addEntry(amountMl, at: waterTimeFor(day));
    onChanged();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.componentsHabitsWaterLogged(
              unit.format(amountMl, locale: locale),
            ),
          ),
          action: SnackBarAction(
            label: l10n.componentsHabitsUndo,
            onPressed: () async {
              try {
                await service.deleteEntry(entry);
              } finally {
                onChanged();
              }
            },
          ),
        ),
      );
    return entry;
  } catch (error) {
    debugPrint('Error logging water: ${error.runtimeType}');
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.componentsHabitsWaterSaveFailed),
        backgroundColor: errorColor,
      ),
    );
    return null;
  }
}
