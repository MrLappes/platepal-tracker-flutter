import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_theme.dart';
import '../../utils/number_parsing.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class MacroSummary extends StatefulWidget {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double? caloriesBurned;
  final bool isCaloriesBurnedEstimated;
  final bool isHealthConnected;
  final double? calorieTarget;
  final double? proteinTarget;
  final double? carbsTarget;
  final double? fatTarget;
  final double? fiberTarget;
  final bool isCollapsible;
  final bool initiallyExpanded;
  final VoidCallback? onAiTipPressed;
  final bool isAiTipLoading;
  final DateTime? selectedDate; // Add selected date parameter

  const MacroSummary({
    super.key,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0,
    this.caloriesBurned,
    this.isCaloriesBurnedEstimated = true,
    this.isHealthConnected = false,
    this.calorieTarget,
    this.proteinTarget,
    this.carbsTarget,
    this.fatTarget,
    this.fiberTarget,
    this.isCollapsible = false,
    this.initiallyExpanded = true,
    this.onAiTipPressed,
    this.isAiTipLoading = false,
    this.selectedDate,
  });

  @override
  State<MacroSummary> createState() => _MacroSummaryState();
}

class _MacroSummaryState extends State<MacroSummary> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  Color _interpolateColor(Color start, Color end, double factor) {
    factor = factor.clamp(0.0, 1.0);
    return Color.lerp(start, end, factor)!;
  }

  Color _getCaloriesColor(double current, double? target) {
    if (target == null) return Colors.grey;

    const yellow = Color(0xFFfacc15);
    const green = Color(0xFF4ade80);
    const red = Color(0xFFef4444);

    final ratio = current / target;

    if (ratio < 0.9) {
      final factor = min(1.0, ratio / 0.9);
      return _interpolateColor(yellow, green, factor);
    } else if (ratio >= 0.9 && ratio <= 1.1) {
      return green;
    } else if (ratio > 1.1 && ratio <= 1.2) {
      final factor = (ratio - 1.1) / 0.1;
      return _interpolateColor(green, yellow, factor);
    } else {
      final factor = min(1.0, (ratio - 1.2) / 0.3);
      return _interpolateColor(yellow, red, factor);
    }
  }

  Color _getProteinColor(double current, double? target) {
    if (target == null) return Colors.grey;

    const lightGreen = Color(0xFFa3e635);
    const green = Color(0xFF4ade80);
    const darkGreen = Color(0xFF16a34a);

    final ratio = current / target;

    if (ratio < 0.7) {
      final factor = min(1.0, ratio / 0.7);
      return _interpolateColor(const Color(0xFFd1d5db), lightGreen, factor);
    } else if (ratio >= 0.7 && ratio < 0.9) {
      final factor = (ratio - 0.7) / 0.2;
      return _interpolateColor(lightGreen, green, factor);
    } else {
      return darkGreen;
    }
  }

  Color _getCarbsColor(double current, double? target) {
    if (target == null) return Colors.grey;

    const yellow = Color(0xFFfacc15);
    const green = Color(0xFF4ade80);
    const red = Color(0xFFef4444);

    final optimalTarget = target;
    final distance = (current - optimalTarget).abs() / optimalTarget;

    if (distance <= 0.2) {
      return green;
    } else if (distance <= 0.5) {
      final factor = (distance - 0.2) / 0.3;
      return _interpolateColor(green, yellow, factor);
    } else {
      final factor = min(1.0, (distance - 0.5) / 0.5);
      return _interpolateColor(yellow, red, factor);
    }
  }

  Color _getFatColor(double current, double? target) {
    if (target == null) return Colors.grey;

    const green = Color(0xFF4ade80);
    const yellow = Color(0xFFfacc15);
    const red = Color(0xFFef4444);

    final ratio = current / target;

    if (ratio < 0.8) {
      return green;
    } else if (ratio >= 0.8 && ratio <= 1) {
      final factor = (ratio - 0.8) / 0.2;
      return _interpolateColor(green, yellow, factor);
    } else {
      final factor = min(1.0, (ratio - 1) / 0.2);
      return _interpolateColor(yellow, red, factor);
    }
  }

  Color _getFiberColor(double current, double? target) {
    if (target == null || target == 0) return Colors.grey;

    const yellow = Color(0xFFfacc15);
    const green = Color(0xFF4ade80);

    final ratio = current / target;

    if (ratio < 1) {
      return _interpolateColor(yellow, green, ratio);
    }
    return green;
  }

  double _getProgressWidth(double current, double? target) {
    if (target == null || target <= 0) return 0.2;

    if (current > target * 1.5) {
      return 1.0;
    }

    return min(1.0, current / target);
  }

  String? _goalStatus(
    BuildContext context,
    double current,
    double? target,
    String unit,
    String locale,
  ) {
    if (target == null || target <= 0) return null;
    final localizations = AppLocalizations.of(context);
    if (current > target) {
      final difference = current - target;
      final amount = formatDecimal(
        difference,
        locale,
        fractionDigits: difference == difference.round() ? 0 : 1,
      );
      return localizations.componentsCalendarMacroSummaryOverBy(amount, unit);
    }
    return localizations.componentsCalendarMacroSummaryPercentOfGoal(
      (current / target * 100).round(),
    );
  }

  Widget _buildMacroBar({
    required String label,
    required double current,
    double? target,
    required String unit,
    required Color color,
    required BuildContext context,
    required String locale,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final progressWidth = _getProgressWidth(current, target);
    final status = _goalStatus(
      context,
      current,
      target,
      unit.isEmpty ? 'kcal' : unit,
      locale,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              target != null
                  ? '${formatDecimal(current, locale, fractionDigits: current == current.toInt() ? 0 : 1)}$unit / ${formatDecimal(target, locale, fractionDigits: target == target.toInt() ? 0 : 1)}$unit'
                  : '${formatDecimal(current, locale, fractionDigits: current == current.toInt() ? 0 : 1)}$unit',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Semantics(
          label: label,
          value:
              status ??
              '${formatDecimal(current, locale, fractionDigits: 0)} $unit',
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progressWidth,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        if (status != null) ...[
          const SizedBox(height: 4),
          ExcludeSemantics(
            child: Text(
              status,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCaloriesBar(
    BuildContext context,
    AppLocalizations l10n,
    String locale,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMacroBar(
                label: l10n.componentsCalendarMacroSummaryCalories,
                current: widget.calories,
                target: widget.calorieTarget,
                unit: '',
                color: _getCaloriesColor(widget.calories, widget.calorieTarget),
                context: context,
                locale: locale,
              ),
            ),
            // Show info icon only when we have real health data (not estimated)
            if (widget.caloriesBurned != null &&
                !widget.isCaloriesBurnedEstimated) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: l10n.componentsCalendarMacroSummaryHealthDataTitle,
                onPressed: () => _showHealthDataInfo(context),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(
                  AppIcons.info,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        // Burned calories & net display
        _buildBurnedCaloriesRow(context, l10n, locale),
      ],
    );
  }

  /// Build a row showing calories burned from Health Connect and net balance
  Widget _buildBurnedCaloriesRow(
    BuildContext context,
    AppLocalizations l10n,
    String locale,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // If health is connected and we have data, show it
    if (widget.caloriesBurned != null && widget.caloriesBurned! > 0) {
      final netCalories = widget.calories - widget.caloriesBurned!;
      final isDeficit = netCalories < 0;

      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            // Burned calories
            Icon(
              AppIcons.flame,
              size: 14,
              color: MacroColors.of(context).calories,
            ),
            const SizedBox(width: 4),
            Text(
              l10n.componentsCalendarMacroSummaryBurned(
                formatDecimal(
                  widget.caloriesBurned!,
                  locale,
                  fractionDigits: 0,
                ),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            // Net calories
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color:
                    isDeficit
                        ? const Color(0xFF4ade80).withValues(alpha: 0.15)
                        : const Color(0xFFfacc15).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDeficit ? AppIcons.trendDown : AppIcons.trendUp,
                    size: 12,
                    color:
                        isDeficit
                            ? const Color(0xFF16a34a)
                            : const Color(0xFFd97706),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.componentsCalendarMacroSummaryNetCalories(
                      '${netCalories >= 0 ? '+' : ''}${formatDecimal(netCalories, locale, fractionDigits: 0)}',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      color:
                          isDeficit
                              ? const Color(0xFF16a34a)
                              : const Color(0xFFd97706),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // If health is connected but no data for this date
    if (widget.isHealthConnected && widget.caloriesBurned == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            Icon(
              AppIcons.flame,
              size: 14,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(width: 4),
            Text(
              l10n.componentsCalendarMacroSummaryNoBurnData,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                fontStyle: FontStyle.italic,
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
    }

    // Not connected — show nothing
    return const SizedBox.shrink();
  }

  void _showHealthDataInfo(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isToday =
        widget.selectedDate != null &&
        _isSameDay(widget.selectedDate!, DateTime.now());

    String title;
    String content;

    if (widget.isCaloriesBurnedEstimated) {
      if (isToday) {
        title = l10n.componentsCalendarMacroSummaryEstimatedCaloriesToday;
        content =
            l10n.componentsCalendarMacroSummaryEstimatedCaloriesTodayMessage;
      } else {
        title = l10n.componentsCalendarMacroSummaryEstimatedCalories;
        content = l10n.componentsCalendarMacroSummaryEstimatedCaloriesMessage;
      }
    } else {
      if (isToday) {
        title = l10n.componentsCalendarMacroSummaryHealthDataTodayPartial;
        content = l10n.componentsCalendarMacroSummaryHealthDataTodayMessage;
      } else {
        title = l10n.componentsCalendarMacroSummaryHealthDataTitle;
        content = l10n.componentsCalendarMacroSummaryHealthDataMessage;
      }
    }

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  widget.isCaloriesBurnedEstimated
                      ? AppIcons.calculator
                      : AppIcons.shieldHeart,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(title)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(content),
                const SizedBox(height: 12),
                Text(
                  l10n.componentsCalendarMacroSummaryEstimatesNote,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.componentsCommonOk),
              ),
            ],
          ),
    );
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();

    if (widget.isCollapsible) {
      return Card(
        child: Column(
          children: [
            // Header with tap to expand/collapse
            InkWell(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final tipWidth = min(320.0, constraints.maxWidth * 0.5);
                    final tipLabel =
                        l10n.componentsCalendarMacroSummaryGetAiTip;
                    final tipText = TextPainter(
                      text: TextSpan(
                        text: tipLabel,
                        style: theme.textTheme.labelLarge,
                      ),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                    )..layout();
                    final useIconOnly = tipText.width + 40 > tipWidth;
                    return Row(
                      children: [
                        Icon(AppIcons.chartBars, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.componentsCalendarMacroSummaryNutritionSummary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (!_isExpanded)
                                Text(
                                  '${formatDecimal(widget.calories, locale, fractionDigits: 0)} ${l10n.componentsCalendarMacroSummaryCalories}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (widget.onAiTipPressed != null) ...[
                          const SizedBox(width: 8),
                          if (useIconOnly)
                            IconButton(
                              onPressed:
                                  widget.isAiTipLoading
                                      ? null
                                      : widget.onAiTipPressed,
                              tooltip: tipLabel,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              icon:
                                  widget.isAiTipLoading
                                      ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                      : const Icon(AppIcons.sparkles),
                            )
                          else
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: tipWidth),
                              child: TextButton.icon(
                                onPressed:
                                    widget.isAiTipLoading
                                        ? null
                                        : widget.onAiTipPressed,
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                icon:
                                    widget.isAiTipLoading
                                        ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                        : const Icon(
                                          AppIcons.sparkles,
                                          size: 16,
                                        ),
                                label: Text(
                                  tipLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                        ],
                        Icon(
                          _isExpanded
                              ? AppIcons.chevronUp
                              : AppIcons.chevronDown,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // Expanded content
            if (_isExpanded) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Calories
                    _buildCaloriesBar(context, l10n, locale),

                    const SizedBox(height: 12),

                    // Protein
                    _buildMacroBar(
                      label: l10n.componentsCalendarMacroSummaryProtein,
                      current: widget.protein,
                      target: widget.proteinTarget,
                      unit: 'g',
                      color: _getProteinColor(
                        widget.protein,
                        widget.proteinTarget,
                      ),
                      locale: locale,
                      context: context,
                    ),
                    const SizedBox(height: 12),

                    // Carbs
                    _buildMacroBar(
                      label: l10n.componentsCalendarMacroSummaryCarbs,
                      current: widget.carbs,
                      target: widget.carbsTarget,
                      unit: 'g',
                      locale: locale,
                      color: _getCarbsColor(widget.carbs, widget.carbsTarget),
                      context: context,
                    ),
                    const SizedBox(height: 12),

                    // Fat
                    _buildMacroBar(
                      label: l10n.componentsCalendarMacroSummaryFat,
                      current: widget.fat,
                      target: widget.fatTarget,
                      locale: locale,
                      unit: 'g',
                      color: _getFatColor(widget.fat, widget.fatTarget),
                      context: context,
                    ),

                    // Fiber (if available)
                    if (widget.fiber > 0 ||
                        (widget.fiberTarget != null &&
                            widget.fiberTarget! > 0)) ...[
                      const SizedBox(height: 12),
                      _buildMacroBar(
                        label: l10n.componentsCalendarMacroSummaryFiber,
                        current: widget.fiber,
                        locale: locale,
                        target: widget.fiberTarget,
                        unit: 'g',
                        color: _getFiberColor(widget.fiber, widget.fiberTarget),
                        context: context,
                      ),
                    ],
                  ],
                ),
              ),
            ] else ...[
              // Compact view - show horizontal progress bars
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildCompactMacroItem(
                        l10n.componentsCalendarMacroSummaryCalories,
                        widget.calories,
                        widget.calorieTarget,
                        _getCaloriesColor(
                          widget.calories,
                          widget.calorieTarget,
                        ),
                        context,
                        unit: 'kcal',
                        locale: locale,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildCompactMacroItem(
                        l10n.componentsCalendarMacroSummaryProtein,
                        widget.protein,
                        widget.proteinTarget,
                        _getProteinColor(widget.protein, widget.proteinTarget),
                        context,
                        unit: 'g',
                        locale: locale,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildCompactMacroItem(
                        l10n.componentsCalendarMacroSummaryCarbs,
                        widget.carbs,
                        widget.carbsTarget,
                        _getCarbsColor(widget.carbs, widget.carbsTarget),
                        context,
                        unit: 'g',
                        locale: locale,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildCompactMacroItem(
                        l10n.componentsCalendarMacroSummaryFat,
                        widget.fat,
                        widget.fatTarget,
                        _getFatColor(widget.fat, widget.fatTarget),
                        context,
                        unit: 'g',
                        locale: locale,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Non-collapsible version (original behavior)
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.componentsCalendarMacroSummaryNutritionSummary,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppIcons.sparkles,
                        size: 14,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.componentsCalendarMacroSummaryGetAiTip,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Calories
            _buildMacroBar(
              label: l10n.componentsCalendarMacroSummaryCalories,
              locale: locale,
              current: widget.calories,
              target: widget.calorieTarget,
              unit: 'kcal',
              color: _getCaloriesColor(widget.calories, widget.calorieTarget),
              context: context,
            ),

            // Protein
            _buildMacroBar(
              locale: locale,
              label: l10n.componentsCalendarMacroSummaryProtein,
              current: widget.protein,
              target: widget.proteinTarget,
              unit: 'g',
              color: _getProteinColor(widget.protein, widget.proteinTarget),
              context: context,
            ),

            // Carbs
            _buildMacroBar(
              label: l10n.componentsCalendarMacroSummaryCarbs,
              current: widget.carbs,
              target: widget.carbsTarget,
              unit: 'g',
              color: _getCarbsColor(widget.carbs, widget.carbsTarget),
              context: context,
              locale: locale,
            ),

            // Fat
            _buildMacroBar(
              label: l10n.componentsCalendarMacroSummaryFat,
              current: widget.fat,
              target: widget.fatTarget,
              unit: 'g',
              color: _getFatColor(widget.fat, widget.fatTarget),
              context: context,
              locale: locale,
            ),

            // Fiber (only show if has value or target)
            if (widget.fiber > 0 ||
                (widget.fiberTarget != null && widget.fiberTarget! > 0))
              _buildMacroBar(
                label: l10n.componentsCalendarMacroSummaryFiber,
                current: widget.fiber,
                target: widget.fiberTarget,
                unit: 'g',
                color: _getFiberColor(widget.fiber, widget.fiberTarget),
                context: context,
                locale: locale,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactMacroItem(
    String label,
    double current,
    double? target,
    Color color,
    BuildContext context, {
    required String unit,
    required String locale,
  }) {
    final theme = Theme.of(context);
    final progressWidth = _getProgressWidth(current, target);
    final status = _goalStatus(context, current, target, unit, locale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall?.copyWith(fontSize: 10)),
        const SizedBox(height: 2),
        Semantics(
          label: label,
          value: status ?? formatDecimal(current, locale, fractionDigits: 0),
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progressWidth,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          formatDecimal(current, locale, fractionDigits: 0),
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 10,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        if (target != null && target > 0)
          ExcludeSemantics(
            child: Text(
              '${(current / target * 100).round()}%',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 10,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
