import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../models/water_entry.dart';
import '../../services/habits/habit_settings.dart';
import '../../utils/number_parsing.dart';
import '../../utils/water_units.dart';
import '../modals/dish_log_modal.dart' show combineMealDateAndTime;

/// Result of the water amount dialog.
class WaterAmountResult {
  const WaterAmountResult(this.amountMl, this.loggedAt);
  final int amountMl;
  final DateTime loggedAt;
}

/// Asks for a water amount (in [unit]) and, when [initialTime] is given, the
/// time of day. Returns null when cancelled.
Future<WaterAmountResult?> showWaterAmountDialog(
  BuildContext context, {
  required WaterUnit unit,
  required DateTime initialTime,
  int? initialMl,
  bool editTime = false,
}) {
  return showDialog<WaterAmountResult>(
    context: context,
    builder:
        (_) => _WaterAmountDialog(
          unit: unit,
          initialTime: initialTime,
          initialMl: initialMl,
          editTime: editTime,
        ),
  );
}

class _WaterAmountDialog extends StatefulWidget {
  const _WaterAmountDialog({
    required this.unit,
    required this.initialTime,
    required this.initialMl,
    required this.editTime,
  });

  final WaterUnit unit;
  final DateTime initialTime;
  final int? initialMl;
  final bool editTime;

  @override
  State<_WaterAmountDialog> createState() => _WaterAmountDialogState();
}

class _WaterAmountDialogState extends State<_WaterAmountDialog> {
  late final TextEditingController _controller = TextEditingController(
    text:
        widget.initialMl == null
            ? ''
            : widget.unit.editValue(widget.initialMl!),
  );
  late DateTime _time = widget.initialTime;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_time),
    );
    if (picked == null || !mounted) return;
    setState(() => _time = combineMealDateAndTime(_time, picked));
  }

  void _submit() {
    final value = parseLocalizedDouble(_controller.text);
    final ml = value == null ? null : widget.unit.toMl(value);
    if (ml == null || !WaterEntry.isValidAmount(ml)) {
      setState(
        () =>
            _error =
                AppLocalizations.of(context).componentsHabitsWaterAmountInvalid,
      );
      return;
    }
    Navigator.of(context).pop(WaterAmountResult(ml, _time));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.componentsHabitsWaterAmountTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [decimalInputFormatter],
            decoration: InputDecoration(
              labelText: l10n.componentsHabitsWaterAmountLabel(
                widget.unit.label,
              ),
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
          if (widget.editTime) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: _pickTime,
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(
                '${l10n.componentsHabitsTime}: '
                '${TimeOfDay.fromDateTime(_time).format(context)}',
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.componentsHabitsCancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.componentsHabitsSave)),
      ],
    );
  }
}

/// Edits the daily water goal. [suggestedMl] comes from the profile weight.
Future<int?> showWaterGoalDialog(
  BuildContext context, {
  required WaterUnit unit,
  required int currentMl,
  int? suggestedMl,
}) {
  return showDialog<int>(
    context: context,
    builder:
        (_) => _WaterGoalDialog(
          unit: unit,
          currentMl: currentMl,
          suggestedMl: suggestedMl,
        ),
  );
}

class _WaterGoalDialog extends StatefulWidget {
  const _WaterGoalDialog({
    required this.unit,
    required this.currentMl,
    required this.suggestedMl,
  });

  final WaterUnit unit;
  final int currentMl;
  final int? suggestedMl;

  @override
  State<_WaterGoalDialog> createState() => _WaterGoalDialogState();
}

class _WaterGoalDialogState extends State<_WaterGoalDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.unit.editValue(widget.currentMl),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = parseLocalizedDouble(_controller.text);
    final ml = value == null ? null : widget.unit.toMl(value);
    if (ml == null ||
        ml < HabitSettings.minWaterGoalMl ||
        ml > HabitSettings.maxWaterGoalMl) {
      setState(
        () =>
            _error = AppLocalizations.of(context).screensHabitsWaterGoalInvalid,
      );
      return;
    }
    Navigator.of(context).pop(ml);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final suggestion = widget.suggestedMl;
    return AlertDialog(
      title: Text(l10n.screensHabitsWaterGoalTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [decimalInputFormatter],
              decoration: InputDecoration(
                labelText: l10n.componentsHabitsWaterAmountLabel(
                  widget.unit.label,
                ),
                errorText: _error,
              ),
              onSubmitted: (_) => _submit(),
            ),
            if (suggestion != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.screensHabitsWaterGoalSuggestion(
                        widget.unit.format(suggestion, locale: locale),
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  TextButton(
                    onPressed:
                        () => setState(
                          () =>
                              _controller.text = widget.unit.editValue(
                                suggestion,
                              ),
                        ),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: Text(l10n.screensHabitsWaterGoalUseSuggestion),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              l10n.screensHabitsWaterGoalHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.componentsHabitsCancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.componentsHabitsSave)),
      ],
    );
  }
}
