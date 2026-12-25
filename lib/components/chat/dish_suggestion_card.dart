import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/themes/app_theme.dart';
import '../../models/dish_models.dart';
import '../../models/dish.dart';
import '../../services/storage/dish_service.dart';
import '../../screens/dish_create_screen.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import '../../utils/number_parsing.dart';
import '../../utils/weight_check.dart';
import 'weight_check_panel.dart';

/// Nutrition profile types for dish analysis
enum NutritionProfile {
  highProtein,
  highCarb,
  highFat,
  balanced,
  unbalanced;

  Color get color {
    switch (this) {
      case NutritionProfile.highProtein:
        return Colors.green;
      case NutritionProfile.highCarb:
        return Colors.orange;
      case NutritionProfile.highFat:
        return Colors.red.shade400;
      case NutritionProfile.balanced:
        return Colors.blue;
      case NutritionProfile.unbalanced:
        return Colors.grey;
    }
  }

  IconData get icon {
    switch (this) {
      case NutritionProfile.highProtein:
        return AppIcons.dumbbell;
      case NutritionProfile.highCarb:
        return AppIcons.wheat;
      case NutritionProfile.highFat:
        return AppIcons.warning;
      case NutritionProfile.balanced:
        return AppIcons.balance;
      case NutritionProfile.unbalanced:
        return AppIcons.help;
    }
  }

  String get emoji {
    switch (this) {
      case NutritionProfile.highProtein:
        return '💪';
      case NutritionProfile.highCarb:
        return '⚡';
      case NutritionProfile.highFat:
        return '⚠️';
      case NutritionProfile.balanced:
        return '⚖️';
      case NutritionProfile.unbalanced:
        return '📊';
    }
  }

  String getEmoji() {
    switch (this) {
      case NutritionProfile.highProtein:
        return '💪';
      case NutritionProfile.highCarb:
        return '⚡';
      case NutritionProfile.highFat:
        return '⚠️';
      case NutritionProfile.balanced:
        return '✨';
      case NutritionProfile.unbalanced:
        return '';
    }
  }
}

class DishSuggestionCard extends StatefulWidget {
  final ProcessedDish dish;
  final bool isReferenced;
  final VoidCallback? onPress;

  /// Logs [dish]; [weightChecked] tells that the weight check owns this copy
  /// of the dish, so the saved copy may be refreshed (see [isUntouchedCopy]).
  final void Function(ProcessedDish dish, bool weightChecked) onLog;
  final Future<ProcessedDish?> Function(ProcessedDish) onInspect;

  /// Offers the weight check: the dish was estimated from a photo and does
  /// not belong to a saved dish. Needs a total weight in g (or ml).
  final bool weightCheck;

  /// What was stored about the weight check of this dish earlier.
  final WeightCheckState? initialWeightCheck;

  /// Called with the adjusted dish and how its weight was settled, so that it
  /// can be stored with the message.
  final void Function(ProcessedDish dish, WeightCheckState state)?
  onWeightCheckChanged;

  /// The ingredients and numbers come from the food photo model (a trial for
  /// some accounts); the card then says so.
  final bool fromFoodPhoto;

  const DishSuggestionCard({
    super.key,
    required this.dish,
    this.isReferenced = false,
    this.onPress,
    required this.onLog,
    required this.onInspect,
    this.weightCheck = false,
    this.initialWeightCheck,
    this.onWeightCheckChanged,
    this.fromFoodPhoto = false,
  });

  @override
  State<DishSuggestionCard> createState() => _DishSuggestionCardState();
}

class _DishSuggestionCardState extends State<DishSuggestionCard>
    with TickerProviderStateMixin {
  final DishService _dishService = DishService();
  late AnimationController _animationController;
  late AnimationController _pulseController;
  late AnimationController _shakeController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shakeAnimation;

  /// The dish as shown: the suggestion, or what the weight check made of it.
  late ProcessedDish _dish = widget.dish;

  /// Null when the weight check is not offered for this dish.
  WeightCheckState? _check;

  bool _loading = false;
  bool _dishExists = false;
  bool _lookupFailed = false;
  NutritionProfile _nutritionProfile = NutritionProfile.unbalanced;
  @override
  void initState() {
    super.initState();
    // A stored check shows at once; a new one waits until the dish is known
    // not to be a saved dish.
    if (widget.initialWeightCheck != null) _check = _initialWeightCheck();

    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    // Start animation
    _animationController.forward();

    // Check if dish exists and analyze nutrition
    _checkDishExists();
    _analyzeNutrition();
  }

  WeightCheckState? _initialWeightCheck() {
    if (!widget.weightCheck) return null;
    final weight = dishWeightGrams(widget.dish);
    if (weight == null) return null;
    final stored = widget.initialWeightCheck;
    if (stored != null) return stored;
    return weight > 0
        ? WeightCheckState(estimatedGrams: weight, original: widget.dish)
        : null;
  }

  /// Takes over [dish] after the user settled the amount.
  void _settle(ProcessedDish? dish, WeightSource source) {
    final check = _check;
    if (dish == null || check == null) return;
    final next = check.copyWith(
      confirmedGrams: dishWeightGrams(dish),
      source: source,
    );
    setState(() {
      _dish = dish;
      _check = next;
    });
    _analyzeNutrition();
    widget.onWeightCheckChanged?.call(dish, next);
  }

  void _handleLog() {
    final check = _check;
    if (check != null && !check.isConfirmed) {
      // Accepting the estimate by logging it is not a confirmed amount.
      final next = check.copyWith(source: WeightSource.logged);
      setState(() => _check = next);
      widget.onWeightCheckChanged?.call(_dish, next);
    }
    widget.onLog(_dish, _check != null);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulseController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  /// Analyzes nutrition to detect dish profile and trigger appropriate animations
  void _analyzeNutrition() {
    final nutrition = _dish.totalNutrition;
    final calories = nutrition.calories;
    final protein = nutrition.protein;
    final carbs = nutrition.carbs;
    final fat = nutrition.fat;

    if (calories <= 0) {
      setState(() => _nutritionProfile = NutritionProfile.unbalanced);
      return;
    }

    // Calculate calories from macros
    final proteinCals = protein * 4;
    final carbsCals = carbs * 4;
    final fatCals = fat * 9;
    final totalMacroCals = proteinCals + carbsCals + fatCals;

    // Calculate percentages
    final proteinPercentage =
        totalMacroCals > 0 ? (proteinCals / totalMacroCals) * 100 : 0;
    final carbsPercentage =
        totalMacroCals > 0 ? (carbsCals / totalMacroCals) * 100 : 0;
    final fatPercentage =
        totalMacroCals > 0 ? (fatCals / totalMacroCals) * 100 : 0;

    // Analyze protein density (grams of protein per 100 calories)
    final proteinDensity = (protein / calories) * 100;

    final previousProfile = _nutritionProfile;
    NutritionProfile newProfile;

    if (proteinDensity >= 10) {
      newProfile = NutritionProfile.highProtein;
    } else if (fatPercentage >= 60) {
      newProfile = NutritionProfile.highFat;
    } else if (carbsPercentage >= 65) {
      newProfile = NutritionProfile.highCarb;
    } else if (proteinPercentage >= 25 &&
        fatPercentage >= 25 &&
        carbsPercentage >= 25) {
      newProfile = NutritionProfile.balanced;
    } else {
      newProfile = NutritionProfile.unbalanced;
    }

    if (newProfile != previousProfile) {
      setState(() => _nutritionProfile = newProfile);
      _triggerProfileAnimation(newProfile);
    }
  }

  /// Triggers appropriate animation based on nutrition profile
  void _triggerProfileAnimation(NutritionProfile profile) {
    switch (profile) {
      case NutritionProfile.highProtein:
      case NutritionProfile.balanced:
        _triggerPositiveAnimation();
        break;
      case NutritionProfile.highFat:
        _triggerWarningAnimation();
        break;
      case NutritionProfile.highCarb:
      case NutritionProfile.unbalanced:
        _triggerNeutralAnimation();
        break;
    }
  }

  /// Triggers positive pulsing animation for good nutrition profiles
  void _triggerPositiveAnimation() {
    _pulseController.repeat(reverse: true);
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) _pulseController.stop();
    });
  }

  /// Triggers warning shake animation for concerning nutrition profiles
  void _triggerWarningAnimation() {
    _shakeController.repeat(reverse: true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) _shakeController.stop();
    });
  }

  /// Triggers neutral animation for informational profiles
  void _triggerNeutralAnimation() {
    _pulseController.forward().then((_) => _pulseController.reverse());
  }

  Future<bool> _checkDishExists() async {
    try {
      final existingDishes = await _dishService.getAllDishes();
      final exists = existingDishes.any(
        (existingDish) =>
            existingDish.name.toLowerCase() == _dish.name.toLowerCase(),
      );
      if (!mounted) return false;
      final saved = existingDishes.where((d) => d.id == _dish.id).firstOrNull;
      setState(() {
        _dishExists = exists;
        _lookupFailed = false;
        // A saved dish keeps its amount. The check stays only for the card's
        // own copy of a dish, until somebody edits it on the dish screen.
        final own =
            saved == null ||
            ((_check != null || widget.initialWeightCheck != null) &&
                isUntouchedCopy(saved.updatedAt, _dish.updatedAt));
        _check = own ? (_check ?? _initialWeightCheck()) : null;
      });
      return true;
    } catch (error) {
      debugPrint('Error checking if dish exists: ${error.runtimeType}');
      if (!mounted) return false;
      setState(() => _lookupFailed = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).screensMealsErrorLoadingDishes,
          ),
        ),
      );
      return false;
    }
  }

  Future<void> _handleInspect() async {
    if (!await _checkDishExists() || !mounted) return;
    if (widget.isReferenced) {
      // For referenced dishes, check if dish exists in database
      await _handleReferencedDishInspect();
    } else {
      // For new dishes, navigate to creation screen
      await _handleNewDishInspect();
    }
  }

  Future<void> _handleReferencedDishInspect() async {
    // For referenced dishes, always go directly to creation screen
    // The _dishExists state is already determined in _checkDishExists()
    await _openDishCreationScreen();
  }

  Future<void> _handleNewDishInspect() async {
    await _openDishCreationScreen();
  }

  /// Opens the dish creation screen with pre-filled data for editing
  Future<void> _openDishCreationScreen() async {
    setState(() => _loading = true);
    try {
      // A stored dish is edited as stored: the card shows one serving only.
      final saved = await _dishService.getDishById(_dish.id);
      // The card's own copy is stale next to its adjusted dish; an edited
      // copy is the user's and wins.
      final stored =
          _check != null &&
                  saved != null &&
                  isUntouchedCopy(saved.updatedAt, _dish.updatedAt)
              ? null
              : saved;
      if (!mounted) return;
      // Navigate to dish creation screen with pre-filled data
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => _buildDishCreationScreen(stored),
        ),
      );
      if (result == true) {
        // Dish was created/updated successfully
        final wasExisting = _dishExists;
        setState(() => _dishExists = true);
        // An edit on the dish screen ends the weight check for this dish.
        await _checkDishExists();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                wasExisting
                    ? AppLocalizations.of(
                      context,
                    ).screensDishCreateDishUpdatedSuccessfully
                    : AppLocalizations.of(
                      context,
                    ).screensDishCreateDishCreatedSuccessfully,
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (error) {
      debugPrint('Error opening dish creation screen: ${error.runtimeType}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              ).componentsChatDishSuggestionCardErrorOpeningDishScreen(
                error.toString(),
              ),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildDishCreationScreen(Dish? stored) {
    // Convert ProcessedDish to Dish for the creation screen
    final dishData =
        stored ??
        Dish(
          id: _dish.id,
          name: _dish.name,
          description: _dish.description,
          imageUrl: _dish.imageUrl,
          ingredients:
              _dish.ingredients.map((ingredient) {
                return Ingredient(
                  id: ingredient.id,
                  name: ingredient.name,
                  amount: ingredient.amount,
                  unit: ingredient.unit,
                  nutrition:
                      ingredient.nutrition != null
                          ? NutritionInfo(
                            calories: ingredient.nutrition!.calories,
                            protein: ingredient.nutrition!.protein,
                            carbs: ingredient.nutrition!.carbs,
                            fat: ingredient.nutrition!.fat,
                            fiber: ingredient.nutrition!.fiber,
                            sugar: ingredient.nutrition!.sugar,
                            sodium: ingredient.nutrition!.sodium,
                          )
                          : null,
                  barcode: ingredient.barcode,
                );
              }).toList(),
          nutrition: NutritionInfo(
            calories: _dish.totalNutrition.calories,
            protein: _dish.totalNutrition.protein,
            carbs: _dish.totalNutrition.carbs,
            fat: _dish.totalNutrition.fat,
            fiber: _dish.totalNutrition.fiber,
            sugar: _dish.totalNutrition.sugar,
            sodium: _dish.totalNutrition.sodium,
          ),
          createdAt: _dish.createdAt,
          updatedAt: _dish.updatedAt,
          isFavorite: _dish.isFavorite,
          category: _dish.mealType?.toJsonValue(),
          servings: _dish.servings,
        );
    return DishCreateScreenAdvanced(
      heroTag: "dish_create_fab_suggestion_${_dish.id}",
      dish: dishData,
      onDishCreated: (createdDish) {
        // The dish was successfully created/updated
        // The navigation result will handle the main UI updates
        debugPrint('Dish created/updated ID: ${createdDish.id}');
      },
    );
  }

  /// First letter of a localized macro name, e.g. P / K / F in German.
  static String _initial(String name) =>
      name.isEmpty ? '' : String.fromCharCode(name.runes.first).toUpperCase();

  Widget _buildNutritionBar(
    String label,
    String fullName,
    double value,
    double maxValue,
    Color color, {
    bool isHighlight = false,
  }) {
    final percentage = (value / maxValue).clamp(0.0, 1.0);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 12,
            child: Text(
              label,
              semanticsLabel: fullName,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 10,
                fontWeight: isHighlight ? FontWeight.w900 : FontWeight.bold,
                color:
                    isHighlight
                        ? color
                        : theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.7,
                        ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: isHighlight ? 8 : 6,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(isHighlight ? 4 : 3),
                border:
                    isHighlight
                        ? Border.all(
                          color: color.withValues(alpha: 0.3),
                          width: 1,
                        )
                        : null,
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: percentage,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(isHighlight ? 4 : 3),
                    boxShadow:
                        isHighlight
                            ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.4),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ]
                            : null,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 28,
            child: Text(
              '${value.round()}g',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 10,
                fontWeight: isHighlight ? FontWeight.w600 : FontWeight.normal,
                color:
                    isHighlight
                        ? color
                        : theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.7,
                        ),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  /// Get contextual button text based on dish state
  String _getButtonText(AppLocalizations l10n, bool isSpecialProfile) {
    if (widget.isReferenced) {
      // For referenced dishes
      if (_dishExists) {
        return isSpecialProfile
            ? '${l10n.componentsChatDishSuggestionCardDetails} ${_nutritionProfile.emoji}'
            : l10n.screensDishCreateEditDish;
      } else {
        return l10n.screensDishCreateCreateDish;
      }
    } else {
      // For new dishes
      if (_dishExists) {
        return isSpecialProfile
            ? '${l10n.componentsChatDishSuggestionCardDetails} ${_nutritionProfile.emoji}'
            : l10n.screensDishCreateEditDish;
      } else {
        return l10n.screensDishCreateCreateDish;
      }
    }
  }

  /// Get contextual button icon based on dish state
  IconData _getButtonIcon(bool isSpecialProfile) {
    if (isSpecialProfile) {
      return AppIcons.chartBars;
    }

    if (widget.isReferenced) {
      // For referenced dishes
      if (_dishExists) {
        return AppIcons.edit;
      } else {
        return AppIcons.addCircle;
      }
    } else {
      // For new dishes
      if (_dishExists) {
        return AppIcons.edit;
      } else {
        return AppIcons.add;
      }
    }
  }

  /// Get tooltip text for the button based on current state
  String _getButtonTooltip(AppLocalizations l10n) {
    if (widget.isReferenced) {
      if (_dishExists) {
        return l10n.screensDishCreateEditDish;
      } else {
        return l10n.screensMealsNoDishesFound;
      }
    } else {
      if (_dishExists) {
        return l10n.screensMealsNoDishesCreated;
      } else {
        return l10n.screensDishCreateCreateDish;
      }
    }
  }

  /// Get visual state color for the card border
  Color _getStateColor(ColorScheme colorScheme) {
    if (widget.isReferenced && !_dishExists) {
      return Colors.orange; // Warning color for missing referenced dishes
    } else if (!widget.isReferenced && _dishExists) {
      return Colors.blue; // Info color for duplicate names
    }
    return colorScheme.outline; // Default color
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final macroColors = MacroColors.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Get profile colors and animation state
    final profileColor = _nutritionProfile.color;
    final isSpecialProfile = _nutritionProfile != NutritionProfile.unbalanced;

    return AnimatedBuilder(
      animation: Listenable.merge([
        _animationController,
        _pulseController,
        _shakeController,
      ]),
      builder: (context, child) {
        return Transform.scale(
          scale:
              _scaleAnimation.value *
              (_nutritionProfile == NutritionProfile.highProtein ||
                      _nutritionProfile == NutritionProfile.balanced
                  ? _pulseAnimation.value
                  : 1.0),
          child: Transform.translate(
            offset:
                _nutritionProfile == NutritionProfile.highFat
                    ? Offset(_shakeAnimation.value, 0)
                    : Offset.zero,
            child: Opacity(
              opacity: _opacityAnimation.value,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors:
                        isSpecialProfile
                            ? isDark
                                ? [
                                  profileColor.withValues(alpha: 0.15),
                                  profileColor.withValues(alpha: 0.08),
                                ]
                                : [
                                  profileColor.withValues(alpha: 0.1),
                                  profileColor.withValues(alpha: 0.05),
                                ]
                            : isDark
                            ? [
                              colorScheme.surfaceContainer,
                              colorScheme.surfaceContainerHighest,
                            ]
                            : [
                              colorScheme.surface,
                              colorScheme.surfaceContainer,
                            ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        isSpecialProfile
                            ? profileColor.withValues(alpha: 0.4)
                            : _getStateColor(
                              colorScheme,
                            ).withValues(alpha: 0.2),
                    width: isSpecialProfile ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          isSpecialProfile
                              ? profileColor.withValues(alpha: 0.2)
                              : colorScheme.shadow.withValues(alpha: 0.1),
                      blurRadius: isSpecialProfile ? 12 : 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile indicator badge (only for special profiles)
                      if (isSpecialProfile) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: profileColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: profileColor.withValues(alpha: 0.5),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _nutritionProfile.icon,
                                size: 12,
                                color: profileColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _nutritionProfile.emoji,
                                style: TextStyle(fontSize: 12),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  _getProfileTitle(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: profileColor,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],

                      // Dish title and calories
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _dish.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: macroColors.calories.withValues(
                                  alpha: isSpecialProfile ? 0.2 : 0.15,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    isSpecialProfile
                                        ? Border.all(
                                          color: macroColors.calories
                                              .withValues(alpha: 0.5),
                                          width: 1,
                                        )
                                        : null,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isSpecialProfile) ...[
                                    Icon(
                                      AppIcons.flame,
                                      size: 12,
                                      color: macroColors.calories,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Flexible(
                                    child: Text(
                                      '${_check?.isConfirmed == false ? '~' : ''}'
                                      '${_dish.totalNutrition.calories.round()} kcal',
                                      semanticsLabel:
                                          _check?.isConfirmed == false
                                              ? l10n
                                                  .componentsChatDishSuggestionCardWeightCheckCaloriesApprox(
                                                    formatCount(
                                                      _dish
                                                          .totalNutrition
                                                          .calories,
                                                      Localizations.localeOf(
                                                        context,
                                                      ).toString(),
                                                    ),
                                                  )
                                              : null,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: macroColors.calories,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (widget.fromFoodPhoto) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.componentsChatDishSuggestionCardFoodPhotoSource,
                          key: const ValueKey('dish-source-label'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // Nutrition indicators with profile-specific highlighting
                      _buildNutritionBar(
                        _initial(l10n.componentsChatDishSuggestionCardProtein),
                        l10n.componentsChatDishSuggestionCardProtein,
                        _dish.totalNutrition.protein,
                        50,
                        macroColors.protein,
                        isHighlight: _shouldHighlightBar('protein'),
                      ),
                      _buildNutritionBar(
                        _initial(l10n.componentsChatDishSuggestionCardCarbs),
                        l10n.componentsChatDishSuggestionCardCarbs,
                        _dish.totalNutrition.carbs,
                        100,
                        macroColors.carbs,
                        isHighlight: _shouldHighlightBar('carbs'),
                      ),
                      _buildNutritionBar(
                        _initial(l10n.componentsChatDishSuggestionCardFat),
                        l10n.componentsChatDishSuggestionCardFat,
                        _dish.totalNutrition.fat,
                        40,
                        macroColors.fat,
                        isHighlight: _shouldHighlightBar('fat'),
                      ),
                      if (_check != null) ...[
                        const SizedBox(height: 12),
                        WeightCheckPanel(
                          dish: _dish,
                          state: _check!,
                          onTotal:
                              (grams, source) => _settle(
                                withTotalWeight(_dish, _check!, grams),
                                source,
                              ),
                          onIngredient:
                              (index, amount) => _settle(
                                withIngredientAmount(_dish, index, amount),
                                WeightSource.ingredient,
                              ),
                        ),
                      ],
                      const SizedBox(height: 16), // Action buttons
                      SizedBox(
                        width: double.infinity,
                        child:
                            _lookupFailed
                                ? SizedBox(
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    onPressed: _checkDishExists,
                                    icon: const Icon(AppIcons.refresh),
                                    label: Text(
                                      l10n.componentsSharedErrorDisplayRetry,
                                    ),
                                  ),
                                )
                                : _dishExists
                                ? _buildLogButton(theme, colorScheme, l10n)
                                : _buildInspectButton(
                                  theme,
                                  colorScheme,
                                  l10n,
                                  isDark,
                                ),
                      ),

                      // Status badge for dish state
                      if (!_lookupFailed &&
                          widget.isReferenced &&
                          !_dishExists) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              AppIcons.warning,
                              size: 14,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.screensMealsNoDishesFound,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ] else if (!_lookupFailed &&
                          !widget.isReferenced &&
                          _dishExists) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              AppIcons.info,
                              size: 14,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.screensMealsNoDishesCreated,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.blue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Gets the appropriate title for the current nutrition profile
  String _getProfileTitle() {
    final l10n = AppLocalizations.of(context);
    switch (_nutritionProfile) {
      case NutritionProfile.highProtein:
        return l10n.componentsChatDishSuggestionCardHighProtein;
      case NutritionProfile.highCarb:
        return l10n.componentsChatDishSuggestionCardHighCarb;
      case NutritionProfile.highFat:
        return l10n.componentsChatDishSuggestionCardHighFat;
      case NutritionProfile.balanced:
        return l10n.componentsChatDishSuggestionCardBalanced;
      case NutritionProfile.unbalanced:
        return l10n.componentsChatDishSuggestionCardUnbalanced;
    }
  }

  /// Determines if a nutrition bar should be highlighted
  bool _shouldHighlightBar(String nutrient) {
    switch (nutrient) {
      case 'protein':
        return _nutritionProfile == NutritionProfile.highProtein;
      case 'carbs':
        return _nutritionProfile == NutritionProfile.highCarb;
      case 'fat':
        return _nutritionProfile == NutritionProfile.highFat;
      default:
        return false;
    }
  }

  Widget _buildLogButton(
    ThemeData theme,
    ColorScheme colorScheme,
    AppLocalizations l10n,
  ) {
    final isSpecialProfile = _nutritionProfile != NutritionProfile.unbalanced;
    final profileColor = _nutritionProfile.color;

    final buttonColors =
        isSpecialProfile
            ? [
              profileColor,
              profileColor.withBlue(
                ((profileColor.b + 30).clamp(0, 255)).toInt(),
              ),
            ]
            : [
              colorScheme.primary,
              colorScheme.primary
                  .withBlue(
                    ((colorScheme.primary.b + 20).clamp(0, 255)).toInt(),
                  )
                  .withRed(
                    ((colorScheme.primary.r - 20).clamp(0, 255)).toInt(),
                  ),
            ];

    return Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: buttonColors,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isSpecialProfile ? profileColor : colorScheme.primary)
                .withValues(alpha: 0.3),
            blurRadius: isSpecialProfile ? 6 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _handleLog,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSpecialProfile ? AppIcons.addCircle : AppIcons.add,
                size: 18,
                color: colorScheme.onPrimary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  isSpecialProfile
                      ? '${l10n.componentsChatDishSuggestionCardLogDish} ${_nutritionProfile.emoji}'
                      : l10n.componentsChatDishSuggestionCardLogDish,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInspectButton(
    ThemeData theme,
    ColorScheme colorScheme,
    AppLocalizations l10n,
    bool isDark,
  ) {
    final isSpecialProfile = _nutritionProfile != NutritionProfile.unbalanced;
    final profileColor = _nutritionProfile.color;

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color:
            isSpecialProfile
                ? profileColor.withValues(alpha: isDark ? 0.3 : 0.1)
                : colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color:
              isSpecialProfile
                  ? profileColor.withValues(alpha: 0.5)
                  : colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isSpecialProfile ? profileColor : colorScheme.primary)
                .withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Tooltip(
          message: _getButtonTooltip(l10n),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _loading ? null : _handleInspect,
            child:
                _loading
                    ? const Center(
                      child: SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getButtonIcon(isSpecialProfile),
                          size: 18,
                          color:
                              isSpecialProfile
                                  ? profileColor
                                  : colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            _getButtonText(l10n, isSpecialProfile),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color:
                                  isSpecialProfile
                                      ? profileColor
                                      : colorScheme.onPrimaryContainer,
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
