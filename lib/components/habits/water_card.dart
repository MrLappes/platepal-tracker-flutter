import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

import '../../utils/water_units.dart';
import '../../widgets/brand/tilli.dart';

/// Quick-add amounts: a glass and a bottle.
const int waterGlassMl = 250;
const int waterBottleMl = 500;

/// Compact water card for the calendar day: today's total against the goal
/// and quick-add buttons. The bar fills up to the goal and stays full above
/// it; nothing is said when the day ends below the goal.
class WaterCard extends StatelessWidget {
  const WaterCard({
    super.key,
    required this.totalMl,
    required this.goalMl,
    required this.unit,
    required this.onAdd,
    required this.onCustom,
    this.onOpen,
  });

  final int totalMl;
  final int goalMl;
  final WaterUnit unit;
  final ValueChanged<int> onAdd;
  final VoidCallback onCustom;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final reached = goalMl > 0 && totalMl >= goalMl;
    final progress = goalMl > 0 ? (totalMl / goalMl).clamp(0.0, 1.0) : 0.0;
    final progressText = l10n.componentsHabitsWaterProgress(
      unit.format(totalMl, locale: locale),
      unit.format(goalMl, locale: locale),
    );

    final String? note =
        totalMl == 0
            ? l10n.componentsHabitsWaterEmpty
            : reached
            ? l10n.componentsHabitsWaterGoalReached
            : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: onOpen != null,
              label: l10n.componentsHabitsWaterOpenDetail,
              child: InkWell(
                onTap: onOpen,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.glass,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.componentsHabitsWaterTitle.toUpperCase(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        flex: 3,
                        child: Text(
                          progressText,
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      if (onOpen != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Icon(
                            AppIcons.chevronRight,
                            size: 18,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Semantics(
                label: l10n.componentsHabitsWaterTitle,
                value: progressText,
                child: ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      color: colorScheme.primary,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Tilli(pose: TilliPose.water, size: 48),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            WaterQuickAddRow(unit: unit, onAdd: onAdd, onCustom: onCustom),
          ],
        ),
      ),
    );
  }
}

/// Glass, bottle and "other amount" buttons.
class WaterQuickAddRow extends StatelessWidget {
  const WaterQuickAddRow({
    super.key,
    required this.unit,
    required this.onAdd,
    required this.onCustom,
  });

  final WaterUnit unit;
  final ValueChanged<int> onAdd;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    Widget quick(String name, int ml) {
      final amount = unit.format(ml, locale: locale);
      return Semantics(
        button: true,
        label: l10n.componentsHabitsWaterAddAmount('$name, $amount'),
        excludeSemantics: true,
        child: OutlinedButton.icon(
          onPressed: () => onAdd(ml),
          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(AppIcons.add, size: 16),
          label: Text('$name · $amount'),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        quick(l10n.componentsHabitsWaterGlass, waterGlassMl),
        quick(l10n.componentsHabitsWaterBottle, waterBottleMl),
        TextButton(
          onPressed: onCustom,
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Text(l10n.componentsHabitsWaterCustom),
        ),
      ],
    );
  }
}
