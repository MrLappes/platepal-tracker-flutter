import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../models/dish.dart';
import '../../models/meal_plan.dart';
import '../../models/meal_type.dart';
import '../../themes/app_icons.dart';
import '../../utils/number_parsing.dart';

/// What the add sheet returns: a dish or a free-text entry for a meal.
class MealPlanAddResult {
  const MealPlanAddResult({
    required this.mealType,
    required this.servings,
    this.dish,
    this.name,
    this.nutritionPerServing,
  });

  final String mealType;
  final double servings;
  final Dish? dish;
  final String? name;
  final NutritionInfo? nutritionPerServing;
}

/// Where the move sheet puts an item.
class MealPlanMoveResult {
  const MealPlanMoveResult(this.date, this.mealType);

  final DateTime date;
  final String mealType;
}

String? _validateNumber(
  BuildContext context,
  String? value, {
  required double min,
  required double max,
  bool required = false,
}) {
  final l10n = AppLocalizations.of(context);
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return required ? l10n.screensMealPlanNumberRange('$min', '$max') : null;
  }
  final number = parseLocalizedDouble(text);
  if (number == null || number < min || number > max) {
    final locale = Localizations.localeOf(context).toString();
    return l10n.screensMealPlanNumberRange(
      formatAmount(min, locale),
      formatAmount(max, locale),
    );
  }
  return null;
}

Widget _sheetFrame(BuildContext context, String title, Widget child) {
  final theme = Theme.of(context);
  return Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: Material(
      color: theme.colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _mealDropdown(
  BuildContext context,
  String value,
  ValueChanged<String> onChanged,
) {
  final l10n = AppLocalizations.of(context);
  return DropdownButtonFormField<String>(
    initialValue: value,
    decoration: InputDecoration(labelText: l10n.screensMealPlanMeal),
    items: [
      for (final type in MealType.values)
        DropdownMenuItem(
          value: type.name,
          child: Text(type.localizedDisplayName(l10n)),
        ),
    ],
    onChanged: (v) => v == null ? null : onChanged(v),
  );
}

/// Bottom sheet to add a dish or free text to one day of the plan.
class MealPlanAddSheet extends StatefulWidget {
  const MealPlanAddSheet({
    super.key,
    required this.day,
    required this.dishes,
    this.initialMealType = 'lunch',
  });

  final DateTime day;
  final List<Dish> dishes;
  final String initialMealType;

  @override
  State<MealPlanAddSheet> createState() => _MealPlanAddSheetState();
}

class _MealPlanAddSheetState extends State<MealPlanAddSheet> {
  final _formKey = GlobalKey<FormState>();
  final _search = TextEditingController();
  final _name = TextEditingController();
  final _servings = TextEditingController(text: '1');
  final _kcal = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  late String _mealType = widget.initialMealType;
  late bool _fromDishes = widget.dishes.isNotEmpty;
  Dish? _dish;

  @override
  void dispose() {
    for (final c in [
      _search,
      _name,
      _servings,
      _kcal,
      _protein,
      _carbs,
      _fat,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _value(TextEditingController c) =>
      c.text.trim().isEmpty ? null : parseLocalizedDouble(c.text);

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final servings = _value(_servings) ?? 1;
    if (_fromDishes) {
      if (_dish == null) return;
      Navigator.of(context).pop(
        MealPlanAddResult(mealType: _mealType, servings: servings, dish: _dish),
      );
      return;
    }
    final kcal = _value(_kcal);
    Navigator.of(context).pop(
      MealPlanAddResult(
        mealType: _mealType,
        servings: servings,
        name: _name.text.trim(),
        nutritionPerServing:
            kcal == null
                ? null
                : NutritionInfo(
                  calories: kcal,
                  protein: _value(_protein) ?? 0,
                  carbs: _value(_carbs) ?? 0,
                  fat: _value(_fat) ?? 0,
                ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final query = _search.text.trim().toLowerCase();
    final matches =
        widget.dishes
            .where((d) => query.isEmpty || d.name.toLowerCase().contains(query))
            .take(50)
            .toList();
    return _sheetFrame(
      context,
      '${l10n.screensMealPlanAddTitle} · ${DateFormat.MMMEd(locale).format(widget.day)}',
      Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(l10n.screensMealPlanFromDishes),
                  icon: const Icon(AppIcons.cutlery),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(l10n.screensMealPlanFreeText),
                  icon: const Icon(AppIcons.edit),
                ),
              ],
              selected: {_fromDishes},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _fromDishes = s.first),
            ),
            const SizedBox(height: 12),
            _mealDropdown(
              context,
              _mealType,
              (v) => setState(() => _mealType = v),
            ),
            const SizedBox(height: 12),
            if (_fromDishes) ...[
              TextField(
                controller: _search,
                decoration: InputDecoration(
                  labelText: l10n.screensMealPlanSearchDishes,
                  prefixIcon: const Icon(AppIcons.search),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              if (matches.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(l10n.screensMealPlanNoDishes),
                )
              else
                RadioGroup<String>(
                  groupValue: _dish?.id,
                  onChanged:
                      (id) => setState(
                        () => _dish = matches.firstWhere((d) => d.id == id),
                      ),
                  child: Column(
                    children: [
                      for (final dish in matches)
                        RadioListTile<String>(
                          value: dish.id,
                          title: Text(dish.name),
                          subtitle: Text(
                            l10n.screensMealPlanItemKcal(
                              formatDecimal(
                                dish.nutritionPerServing.calories,
                                locale,
                                fractionDigits: 0,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ] else ...[
              TextFormField(
                controller: _name,
                maxLength: MealPlanItem.maxNameLength,
                decoration: InputDecoration(
                  labelText: l10n.screensMealPlanFreeTextName,
                ),
                validator:
                    (v) =>
                        (v ?? '').trim().isEmpty
                            ? l10n.screensMealPlanNameRequired
                            : null,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.screensMealPlanPerServingOptional,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 4),
              _numberField(
                context,
                _kcal,
                l10n.screensMealPlanKcalField,
                MealPlanItem.maxCalories,
              ),
              _numberField(
                context,
                _protein,
                l10n.screensMealPlanProteinField,
                MealPlanItem.maxGrams,
              ),
              _numberField(
                context,
                _carbs,
                l10n.screensMealPlanCarbsField,
                MealPlanItem.maxGrams,
              ),
              _numberField(
                context,
                _fat,
                l10n.screensMealPlanFatField,
                MealPlanItem.maxGrams,
              ),
            ],
            const SizedBox(height: 8),
            TextFormField(
              controller: _servings,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [decimalInputFormatter],
              decoration: InputDecoration(
                labelText: l10n.screensMealPlanServingsField,
              ),
              validator:
                  (v) => _validateNumber(
                    context,
                    v,
                    min: MealPlanItem.minServings,
                    max: MealPlanItem.maxServings,
                    required: true,
                  ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _fromDishes && _dish == null ? null : _submit,
              child: Text(l10n.screensMealPlanAdd),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberField(
    BuildContext context,
    TextEditingController controller,
    String label,
    double max,
  ) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [decimalInputFormatter],
      decoration: InputDecoration(labelText: label),
      validator: (v) => _validateNumber(context, v, min: 0, max: max),
    ),
  );
}

/// Bottom sheet to move an item to another day of the week and/or meal.
class MealPlanMoveSheet extends StatefulWidget {
  const MealPlanMoveSheet({
    super.key,
    required this.item,
    required this.weekStart,
  });

  final MealPlanItem item;
  final DateTime weekStart;

  @override
  State<MealPlanMoveSheet> createState() => _MealPlanMoveSheetState();
}

class _MealPlanMoveSheetState extends State<MealPlanMoveSheet> {
  late DateTime _date = widget.item.date;
  late String _mealType = widget.item.mealType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final start = widget.weekStart;
    return _sheetFrame(
      context,
      l10n.screensMealPlanMoveTitle,
      ListView(
        shrinkWrap: true,
        children: [
          Text(
            l10n.screensMealPlanDay,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < 7; i++)
                Builder(
                  builder: (context) {
                    final day = DateTime(
                      start.year,
                      start.month,
                      start.day + i,
                    );
                    return ChoiceChip(
                      label: Text(DateFormat.MMMEd(locale).format(day)),
                      selected: day == _date,
                      onSelected: (_) => setState(() => _date = day),
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          _mealDropdown(
            context,
            _mealType,
            (v) => setState(() => _mealType = v),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed:
                () => Navigator.of(
                  context,
                ).pop(MealPlanMoveResult(_date, _mealType)),
            child: Text(l10n.screensMealPlanSave),
          ),
        ],
      ),
    );
  }
}

/// Dialog asking for a number of servings.
Future<double?> showMealPlanServingsDialog(
  BuildContext context,
  double current,
) => showDialog<double>(
  context: context,
  builder: (_) => _ServingsDialog(current: current),
);

class _ServingsDialog extends StatefulWidget {
  const _ServingsDialog({required this.current});

  final double current;

  @override
  State<_ServingsDialog> createState() => _ServingsDialogState();
}

class _ServingsDialogState extends State<_ServingsDialog> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController get _controller => _controllerOrNull!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).toString();
    _controllerOrNull ??= TextEditingController(
      text: formatAmount(widget.current, locale),
    );
  }

  TextEditingController? _controllerOrNull;

  @override
  void dispose() {
    _controllerOrNull?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.screensMealPlanChangeServings),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [decimalInputFormatter],
          decoration: InputDecoration(
            labelText: l10n.screensMealPlanServingsField,
          ),
          validator:
              (v) => _validateNumber(
                context,
                v,
                min: MealPlanItem.minServings,
                max: MealPlanItem.maxServings,
                required: true,
              ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.screensMealPlanCancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(parseLocalizedDouble(_controller.text));
          },
          child: Text(l10n.screensMealPlanSave),
        ),
      ],
    );
  }
}

/// Dialog asking for per-serving values of a free-text item before it is
/// logged.
Future<NutritionInfo?> showMealPlanValuesDialog(
  BuildContext context,
  String name,
) => showDialog<NutritionInfo>(
  context: context,
  builder: (_) => _ValuesDialog(name: name),
);

class _ValuesDialog extends StatefulWidget {
  const _ValuesDialog({required this.name});

  final String name;

  @override
  State<_ValuesDialog> createState() => _ValuesDialogState();
}

class _ValuesDialogState extends State<_ValuesDialog> {
  final _formKey = GlobalKey<FormState>();
  final _fields = List.generate(4, (_) => TextEditingController());

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  double _value(int i) => parseLocalizedDouble(_fields[i].text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = [
      l10n.screensMealPlanKcalField,
      l10n.screensMealPlanProteinField,
      l10n.screensMealPlanCarbsField,
      l10n.screensMealPlanFatField,
    ];
    return AlertDialog(
      title: Text(l10n.screensMealPlanNeedsValuesTitle),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.screensMealPlanNeedsValuesBody(widget.name)),
              for (var i = 0; i < 4; i++)
                TextFormField(
                  controller: _fields[i],
                  autofocus: i == 0,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [decimalInputFormatter],
                  decoration: InputDecoration(labelText: labels[i]),
                  validator:
                      (v) => _validateNumber(
                        context,
                        v,
                        min: 0,
                        max:
                            i == 0
                                ? MealPlanItem.maxCalories
                                : MealPlanItem.maxGrams,
                        required: i == 0,
                      ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.screensMealPlanCancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(
              NutritionInfo(
                calories: _value(0),
                protein: _value(1),
                carbs: _value(2),
                fat: _value(3),
              ),
            );
          },
          child: Text(l10n.screensMealPlanLogThis),
        ),
      ],
    );
  }
}
