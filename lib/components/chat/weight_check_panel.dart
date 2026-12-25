import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

import '../../models/dish_models.dart';
import '../../utils/number_parsing.dart';
import '../../utils/weight_check.dart';

const double _minTarget = 48;

/// "How much was it?" on the card of a dish estimated from a photo: chips for
/// the total, a field for an exact weight and a closed list of ingredients.
/// It only shows and reports; [DishSuggestionCard] keeps the dish.
class WeightCheckPanel extends StatelessWidget {
  final ProcessedDish dish;
  final WeightCheckState state;
  final void Function(double grams, WeightSource source) onTotal;
  final void Function(int index, double amount) onIngredient;

  const WeightCheckPanel({
    super.key,
    required this.dish,
    required this.state,
    required this.onTotal,
    required this.onIngredient,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final total = dishWeightGrams(dish) ?? 0;
    final steps = offeredWeightSteps(state.estimatedGrams);
    final estimate = estimateChipGrams(state.estimatedGrams);
    final typed = state.source == WeightSource.typed;
    final selected = selectedWeight(state, total);
    String grams(double g) => formatAmount(g, locale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.componentsChatDishSuggestionCardWeightCheckTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            // In order of size, with the estimate where it belongs.
            for (final step in [...steps, estimate]..sort())
              if (step == estimate)
                ChoiceChip(
                  key: const ValueKey('weight-chip-estimate'),
                  label: Text(
                    '~${grams(estimate)} g',
                    semanticsLabel: l10n
                        .componentsChatDishSuggestionCardWeightCheckEstimateChipLabel(
                          grams(estimate),
                        ),
                  ),
                  selected: selected == estimate,
                  showCheckmark: false,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected:
                      (_) => onTotal(state.estimatedGrams, WeightSource.chip),
                )
              else
                ChoiceChip(
                  key: ValueKey('weight-chip-${step.round()}'),
                  label: Text(
                    '${grams(step)} g',
                    semanticsLabel: l10n
                        .componentsChatDishSuggestionCardWeightCheckChipLabel(
                          grams(step),
                        ),
                  ),
                  selected: selected == step,
                  showCheckmark: false,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => onTotal(step, WeightSource.chip),
                ),
            // A button, not a chip: its text wraps at large text sizes.
            (typed ? FilledButton.tonal : OutlinedButton.new)(
              key: const ValueKey('weight-chip-typed'),
              style: ButtonStyle(
                minimumSize: const WidgetStatePropertyAll(
                  Size(_minTarget, _minTarget),
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              onPressed: () => _askWeight(context, total),
              child: Text(
                typed
                    ? l10n
                        .componentsChatDishSuggestionCardWeightCheckTypedWeight(
                          grams(total.roundToDouble()),
                        )
                    : l10n
                        .componentsChatDishSuggestionCardWeightCheckEnterWeight,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        if (steps.contains(fullPlateGrams))
          Text(
            l10n.componentsChatDishSuggestionCardWeightCheckFullPlateHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        // The bubble paints a background; the tile needs its own Material.
        Material(
          type: MaterialType.transparency,
          child: Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: const ValueKey('weight-ingredients'),
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              trailing: const Icon(AppIcons.chevronDown),
              title: Text(
                l10n.componentsChatDishSuggestionCardWeightCheckAdjustIngredients,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                l10n.componentsChatDishSuggestionCardWeightCheckTotal(
                  grams(total.roundToDouble()),
                ),
                style: theme.textTheme.bodySmall,
              ),
              children: [
                for (var i = 0; i < dish.ingredients.length; i++)
                  _IngredientRow(
                    key: ValueKey(
                      'weight-ingredient-${dish.ingredients[i].id}',
                    ),
                    ingredient: dish.ingredients[i],
                    locale: locale,
                    onChanged: (amount) => onIngredient(i, amount),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _askWeight(BuildContext context, double current) async {
    final value = await showDialog<double>(
      context: context,
      builder:
          (_) => _WeightDialog(
            initial: formatAmount(
              current.roundToDouble(),
              Localizations.localeOf(context).toString(),
            ),
          ),
    );
    if (value != null) onTotal(value, WeightSource.typed);
  }
}

class _WeightDialog extends StatefulWidget {
  final String initial;

  const _WeightDialog({required this.initial});

  @override
  State<_WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<_WeightDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final value = parseWeightInput(_controller.text);
    if (value != null) Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final button = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(_minTarget, _minTarget)),
    );
    return AlertDialog(
      title: Text(l10n.componentsChatDishSuggestionCardWeightCheckDialogTitle),
      content: TextField(
        key: const ValueKey('weight-total-field'),
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [decimalInputFormatter],
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _apply(),
        decoration: InputDecoration(
          labelText:
              l10n.componentsChatDishSuggestionCardWeightCheckDialogField,
          suffixText: 'g',
        ),
      ),
      actions: [
        TextButton(
          style: button,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const ValueKey('weight-total-apply'),
          style: button,
          onPressed: _apply,
          child: Text(l10n.componentsChatDishSuggestionCardWeightCheckApply),
        ),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  final FoodIngredient ingredient;
  final String locale;
  final ValueChanged<double> onChanged;

  const _IngredientRow({
    super.key,
    required this.ingredient,
    required this.locale,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final step = ingredientStep(ingredient.unit);
    final name = ingredient.name;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: theme.textTheme.bodyMedium),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                tooltip: l10n.componentsChatDishSuggestionCardWeightCheckLess(
                  name,
                ),
                constraints: const BoxConstraints(
                  minWidth: _minTarget,
                  minHeight: _minTarget,
                ),
                icon: const Icon(AppIcons.remove),
                onPressed:
                    ingredient.amount <= 0
                        ? null
                        : () => onChanged(
                          (ingredient.amount - step).clamp(
                            0.0,
                            double.infinity,
                          ),
                        ),
              ),
              SizedBox(
                width: 88,
                child: _AmountField(
                  amount: ingredient.amount,
                  locale: locale,
                  label: l10n.componentsChatDishSuggestionCardWeightCheckAmount(
                    name,
                  ),
                  onChanged: onChanged,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(ingredient.unit, style: theme.textTheme.bodyMedium),
              ),
              IconButton(
                tooltip: l10n.componentsChatDishSuggestionCardWeightCheckMore(
                  name,
                ),
                constraints: const BoxConstraints(
                  minWidth: _minTarget,
                  minHeight: _minTarget,
                ),
                icon: const Icon(AppIcons.add),
                onPressed: () => onChanged(ingredient.amount + step),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Editable amount; applies on submit and when it loses focus.
class _AmountField extends StatefulWidget {
  final double amount;
  final String locale;
  final String label;
  final ValueChanged<double> onChanged;

  const _AmountField({
    required this.amount,
    required this.locale,
    required this.label,
    required this.onChanged,
  });

  @override
  State<_AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<_AmountField> {
  late final TextEditingController _controller = TextEditingController(
    text: formatAmount(widget.amount, widget.locale),
  );
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
    });
  }

  @override
  void didUpdateWidget(_AmountField old) {
    super.didUpdateWidget(old);
    if (old.amount != widget.amount && !_focus.hasFocus) _show();
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _show() => _controller.text = formatAmount(widget.amount, widget.locale);

  void _commit() {
    final value = parseLocalizedDouble(_controller.text);
    if (value == null || value < 0) {
      _show();
    } else if (value != widget.amount) {
      widget.onChanged(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [decimalInputFormatter],
      textAlign: TextAlign.center,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _commit(),
      decoration: InputDecoration(
        isDense: true,
        labelText: widget.label,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      ),
    );
  }
}
