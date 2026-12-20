import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import '../models/dish.dart';
import '../models/meal_type.dart';
import '../models/user_profile.dart';
import '../services/storage/dish_service.dart';
import '../services/health_service.dart';
import '../repositories/user_profile_repository.dart';
import '../services/user_session_service.dart';
import '../services/ai/ai_consent_service.dart';
import '../services/chat/openai_service.dart';
import '../components/ai/ai_consent_sheet.dart';
import '../components/ai/ai_notice.dart';
import '../components/ai/report_ai_sheet.dart';
import '../components/calendar/calendar_day_detail.dart';
import '../components/calendar/macro_summary.dart';
import '../components/modals/dish_log_modal.dart';
import '../components/modals/log_food_sheet.dart';
import '../components/habits/streak_chip.dart';
import '../components/habits/water_actions.dart';
import '../components/habits/water_card.dart';
import '../components/habits/water_dialogs.dart';
import '../services/habits/goal_celebration.dart';
import '../services/habits/habit_settings.dart';
import '../services/habits/streak.dart';
import '../services/habits/streak_service.dart';
import '../services/habits/water_service.dart';
import '../utils/water_units.dart';
import '../widgets/brand/tilli.dart';
import '../widgets/brand/tilli_snack_bar.dart';
import 'water_screen.dart' show waterRouteFor;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import '../components/ui/offline_banner.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.openLogFoodOnStart = false});

  /// Opens the log food sheet once the calendar has loaded.
  final bool openLogFoodOnStart;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final DishService _dishService = DishService();
  final HealthService _healthService = HealthService();
  late final UserProfileRepository _userProfileRepository;
  final OpenAIService _openAIService = OpenAIService();
  final WaterService _waterService = WaterService();
  final StreakService _streakService = StreakService();
  HabitSettings _habits = const HabitSettings();
  StreakSummary _streak = StreakSummary.empty;
  int? _waterTotalMl;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;
  bool _isLoadingSummary = false;
  DailyMacroSummary? _selectedDaySummary;
  List<DishLog> _selectedDayLogs = [];
  bool _hasLoadedDayLogs = false;
  int _selectionRequestId = 0;
  UserProfile? _userProfile;
  bool _profileLoadFailed = false;
  bool _initializationFailed = false;
  final bool _isMacroSummaryExpanded = true;
  // ignore: unused_field
  bool _isGeneratingTip = false;

  // Calendar navigation state
  late DateTime _weekStartDate;
  int _calendarMonth = DateTime.now().month - 1; // 0-based
  int _calendarYear = DateTime.now().year;
  Set<DateTime> _datesWithLogs = {};
  int? _firstDayOfWeekIndex;
  int _markerRequestId = 0;
  bool _openedLogFoodOnStart = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    if (firstDay == _firstDayOfWeekIndex) return;
    final isInitialWeek = _firstDayOfWeekIndex == null;
    _firstDayOfWeekIndex = firstDay;
    _setWeekForDate(_selectedDate);
    if (!isInitialWeek) _loadCalendarDates();
  }

  Future<void> _init() async {
    setState(() {
      _isLoading = true;
      _initializationFailed = false;
    });
    try {
      await _initializeServices();
      if (!mounted) return;
      await _fetchCalendarData();
      if (widget.openLogFoodOnStart && !_openedLogFoodOnStart && mounted) {
        _openedLogFoodOnStart = true;
        _openLogFood();
      }
    } catch (error) {
      debugPrint('Error initializing calendar: ${error.runtimeType}');
      if (mounted) {
        setState(() {
          _initializationFailed = true;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _initializeServices() async {
    final prefs = await SharedPreferences.getInstance();
    final userSessionService = UserSessionService(prefs);
    _userProfileRepository = UserProfileRepository(
      userSessionService: userSessionService,
    );
  }

  void _setWeekForDate(DateTime date) {
    final daysSinceWeekStart =
        (date.weekday % 7 - _firstDayOfWeekIndex! + 7) % 7;
    _weekStartDate = DateTime(
      date.year,
      date.month,
      date.day - daysSinceWeekStart,
    );
  }

  Future<void> _fetchCalendarData() async {
    setState(() => _isLoading = true);

    try {
      await _loadUserProfile();
      if (!mounted) return;
      await _loadHabits();
      if (!mounted) return;
      await _loadCalendarDates();
      if (!mounted) return;
      await _handleDateSelect(_selectedDate);
    } catch (error) {
      debugPrint('Error fetching calendar data: ${error.runtimeType}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadUserProfile() async {
    try {
      final userProfile = await _userProfileRepository.getCurrentUserProfile();
      debugPrint('Loaded user profile: ${userProfile != null}');
      if (userProfile != null) {
        debugPrint('User profile id: ${userProfile.id}');
        debugPrint('User profile has goals');
      } else {
        debugPrint('User profile not found');
      }

      if (!mounted) return;
      setState(() {
        _userProfile = userProfile;
        _profileLoadFailed = false;
      });
    } catch (error) {
      debugPrint('Error loading user profile: ${error.runtimeType}');
      if (mounted) setState(() => _profileLoadFailed = true);
    }
  }

  WaterUnit get _waterUnit =>
      WaterUnit.fromPreferredUnit(_userProfile?.preferredUnit);

  Future<void> _loadHabits() async {
    try {
      final habits = await HabitSettings.load();
      if (!mounted) return;
      setState(() => _habits = habits);
      await _loadStreak();
    } catch (error) {
      debugPrint('Error loading habit settings: ${error.runtimeType}');
    }
  }

  Future<void> _loadStreak() async {
    if (!_habits.streaksEnabled) {
      if (mounted) setState(() => _streak = StreakSummary.empty);
      return;
    }
    try {
      final summary = await _streakService.summary(
        today: DateTime.now(),
        graceDaysPerWeek: _habits.graceDaysPerWeek,
        firstDayOfWeek: weekdayFromMaterialIndex(_firstDayOfWeekIndex ?? 1),
      );
      if (mounted) setState(() => _streak = summary);
    } catch (error) {
      debugPrint('Error loading streak: ${error.runtimeType}');
    }
  }

  Future<void> _loadWater(DateTime date) async {
    try {
      final total = await _waterService.totalForDate(date);
      if (!mounted || !_isSameDay(date, _selectedDate)) return;
      setState(() => _waterTotalMl = total);
    } catch (error) {
      debugPrint('Error loading water: ${error.runtimeType}');
    }
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _onWaterChanged() async {
    await _loadWater(_selectedDate);
    await _loadStreak();
  }

  Future<void> _addWater(int ml) => logWaterWithUndo(
    context,
    service: _waterService,
    amountMl: ml,
    day: _selectedDate,
    unit: _waterUnit,
    onChanged: _onWaterChanged,
  );

  Future<void> _addCustomWater() async {
    final result = await showWaterAmountDialog(
      context,
      unit: _waterUnit,
      initialTime: waterTimeFor(_selectedDate),
    );
    if (result == null || !mounted) return;
    await _addWater(result.amountMl);
  }

  Future<void> _openWater() async {
    await context.push(waterRouteFor(_selectedDate));
    if (!mounted) return;
    await _loadHabits();
    await _loadWater(_selectedDate);
  }

  Future<void> _openStreakSheet() async {
    final day = _selectedDate;
    final isRest = await _streakService.isRestDay(day);
    if (!mounted) return;
    await showStreakSheet(
      context,
      summary: _streak,
      graceDaysPerWeek: _habits.graceDaysPerWeek,
      day: day,
      isRestDay: isRest,
      onRestDayChanged: (value) async {
        await _streakService.setRestDay(day, value);
        await _loadStreak();
      },
      onOpenSettings: () async {
        await context.push('/settings/habits');
        if (mounted) await _loadHabits();
      },
    );
  }

  /// Once a day, quietly, when today's own targets are reached.
  Future<void> _maybeCelebrate(DailyMacroSummary summary) async {
    if (!_habits.celebrationsEnabled) return;
    final today = DateTime.now();
    if (!_isSameDay(_selectedDate, today)) return;
    final goals = _userProfile?.goals;
    if (goals == null) return;
    final reached = GoalCelebration.targetsReached(
      calories: summary.calories,
      calorieTarget: goals.targetCalories,
      protein: summary.protein,
      proteinTarget: goals.targetProtein,
    );
    if (!reached || !await GoalCelebration.claimToday(today)) return;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      tilliSnackBar(
        AppLocalizations.of(context).componentsHabitsTargetsReached,
        pose: TilliPose.goal,
      ),
    );
  }

  Future<void> _openProfile() async {
    await context.push('/settings/profile');
    if (!mounted) return;
    await _retryProfileLoad();
  }

  Future<void> _retryProfileLoad() async {
    await _loadUserProfile();
    if (!mounted) return;
    await _handleDateSelect(_selectedDate);
  }

  Future<void> _createDishFromCalendar() async {
    final created = await context.push<bool>('/dishes/create');
    if (!mounted || created != true) return;
    await _openLogFood();
  }

  Future<void> _openLogFood({String? mealType}) async {
    final logged = await showLogFoodFlow(
      context,
      dishService: _dishService,
      date: _selectedDate,
      mealType: mealType,
      onCreateDish: _createDishFromCalendar,
    );
    if (!mounted || !logged) return;
    await _refreshSelectedDay();
  }

  Future<void> _refreshSelectedDay() async {
    await _handleDateSelect(_selectedDate);
    if (mounted) await _loadCalendarDates();
    if (mounted) await _loadStreak();
  }

  Future<void> _editLog(DishLog log) async {
    final l10n = AppLocalizations.of(context);
    Dish? current;
    if (!log.isQuickAdd) {
      try {
        current = await _dishService.getDishById(log.dishId);
      } catch (error) {
        debugPrint('Error loading dish for edit: ${error.runtimeType}');
      }
    }
    if (!mounted) return;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => DishLogModal(
            dish: dishForLog(
              log,
              current: current,
              fallbackName: _logName(log, l10n),
            ),
            existingLog: log,
            dishService: _dishService,
          ),
    );
    if (!mounted || saved != true) return;
    await _refreshSelectedDay();
  }

  Future<void> _copyLogTo(DishLog log, DateTime day) async {
    final l10n = AppLocalizations.of(context);
    try {
      await _dishService.copyDishLog(log, day);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.screensCalendarEntriesCopied(1))),
        );
      await _refreshSelectedDay();
    } catch (error) {
      debugPrint('Error copying log: ${error.runtimeType}');
      if (!mounted) return;
      _showCopyFailed();
    }
  }

  Future<void> _copyLogToPickedDate(DishLog log) async {
    final now = DateTime.now();
    final first = DateTime(now.year - 5);
    final last = now.add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: _selectedDate.isBefore(first) ? _selectedDate : first,
      lastDate: _selectedDate.isAfter(last) ? _selectedDate : last,
    );
    if (!mounted || picked == null) return;
    await _copyLogTo(log, picked);
  }

  Future<void> _copyMealFromPreviousDay(MealType type) async {
    final l10n = AppLocalizations.of(context);
    final mealName = type.localizedDisplayName(l10n);
    try {
      final copied = await _dishService.copyMealFromPreviousDay(
        day: _selectedDate,
        mealType: type.toJsonValue(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              copied == 0
                  ? l10n.screensCalendarNothingToCopy(mealName)
                  : l10n.screensCalendarEntriesCopied(copied),
            ),
          ),
        );
      if (copied > 0) await _refreshSelectedDay();
    } catch (error) {
      debugPrint('Error copying meal: ${error.runtimeType}');
      if (!mounted) return;
      _showCopyFailed();
    }
  }

  void _showCopyFailed() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).screensCalendarCopyFailed),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  String _logName(DishLog log, AppLocalizations l10n) =>
      log.dish?.name ??
      log.dishName ??
      (log.isQuickAdd
          ? l10n.componentsModalsLogFoodQuickAdd
          : l10n.componentsCalendarCalendarDayDetailUnknownDish);

  Future<void> _loadCalendarDates() async {
    final requestId = ++_markerRequestId;
    final weekEndDate = DateTime(
      _weekStartDate.year,
      _weekStartDate.month,
      _weekStartDate.day + 6,
    );
    final months = {
      DateTime(_weekStartDate.year, _weekStartDate.month),
      DateTime(weekEndDate.year, weekEndDate.month),
    };
    try {
      final dateGroups = await Future.wait(
        months.map((month) async {
          final days = await _dishService.getDatesWithLogsInMonth(
            month.year,
            month.month,
          );
          return days.map((day) => DateTime(month.year, month.month, day));
        }),
      );
      // Days that only have water entries count for the streak, so they get
      // a marker too.
      final loggedDays = await _streakService.loggedDays();
      if (!mounted || requestId != _markerRequestId) return;
      setState(() {
        _datesWithLogs = {
          ...dateGroups.expand((dates) => dates),
          for (final day in loggedDays)
            if (months.contains(DateTime(day.year, day.month)))
              DateTime(day.year, day.month, day.day),
        };
      });
    } catch (error) {
      debugPrint('Error fetching dates with logs: ${error.runtimeType}');
      if (!mounted || requestId != _markerRequestId) return;
      setState(() {
        _datesWithLogs = {};
      });
      _showLoadError(
        AppLocalizations.of(context).screensCalendarFailedToLoadDates,
        _loadCalendarDates,
      );
    }
  }

  void _showLoadError(String message, VoidCallback retry) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: AppLocalizations.of(context).componentsSharedErrorDisplayRetry,
          onPressed: retry,
        ),
      ),
    );
  }

  Future<void> _handleDateSelect(DateTime date) async {
    final requestId = ++_selectionRequestId;
    setState(() {
      _selectedDate = date;
      _selectedDaySummary = null;
      _selectedDayLogs = [];
      _hasLoadedDayLogs = false;
      _isLoadingSummary = true;
      _waterTotalMl = null;
    });
    _loadWater(date);
    try {
      final logs = await _dishService.getDishLogsForDate(date);
      if (!mounted || requestId != _selectionRequestId) return;
      setState(() {
        _selectedDayLogs = logs;
        _hasLoadedDayLogs = true;
      });
      final summary = await _dishService.getMacroSummaryForDate(date);
      if (!mounted || requestId != _selectionRequestId) return;
      setState(() {
        _selectedDaySummary = summary;
      });
      await _maybeCelebrate(summary);
    } catch (error) {
      debugPrint('Error loading logs for date: ${error.runtimeType}');
      if (!mounted || requestId != _selectionRequestId) return;
      _showLoadError(
        _hasLoadedDayLogs
            ? AppLocalizations.of(context).screensCalendarFailedToLoadSummary
            : AppLocalizations.of(
              context,
            ).componentsCalendarCalendarDayDetailErrorLoadingMeals,
        () {
          if (_selectedDate == date) _handleDateSelect(date);
        },
      );
    } finally {
      if (mounted && requestId == _selectionRequestId) {
        setState(() => _isLoadingSummary = false);
      }
    }
  }

  Future<void> _handleDeleteLog(DishLog log) async {
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(l10n.screensCalendarDeleteLog),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.screensCalendarDeleteLogConfirmation),
                if (_healthService.isConnected) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        AppIcons.info,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(
                            context,
                          ).screensCalendarHealthDeleteWarning,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  l10n.componentsChatBotProfileCustomizationDialogCancel,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                child: Text(l10n.componentsDishesDishCardDelete),
              ),
            ],
          ),
    );
    if (!mounted) return;
    if (confirmed == true) {
      try {
        await _dishService.deleteDishLog(log.id);
        if (!mounted) return;
        await _loadCalendarDates();
        if (!mounted) return;
        await _handleDateSelect(_selectedDate);
        if (!mounted) return;
        await _loadStreak();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.screensCalendarMealLogDeletedSuccessfully),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.screensCalendarFailedToDeleteMealLog),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _getAiTip() async {
    final l10n = AppLocalizations.of(context);
    try {
      final isConfigured = await _openAIService.isConfigured();
      if (!mounted) return;
      if (isConfigured) {
        final mode =
            await _openAIService.getIsManagedMode()
                ? AiMode.managed
                : AiMode.byok;
        final hasConsent = await AiConsentService.hasConsent(mode);
        if (!mounted) return;
        if (!hasConsent) {
          final accepted = await showAiConsentSheet(context, mode: mode);
          if (!accepted || !mounted) return;
        }
      }
      if (!isConfigured) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.screensCalendarConfigureApiKeyForAiTips),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        return;
      }

      setState(() => _isGeneratingTip = true);
      // Build context for AI recommendation
      final summary = _selectedDaySummary;
      final profile = _userProfile;
      final goals = profile?.goals;

      String contextMessage = 'Based on my nutrition today:\n';

      if (summary != null) {
        contextMessage += '- Calories: ${summary.calories.toStringAsFixed(0)}';
        if (goals != null) {
          contextMessage +=
              ' / ${goals.targetCalories.toStringAsFixed(0)} target';
        }
        contextMessage += '\n- Protein: ${summary.protein.toStringAsFixed(1)}g';
        if (goals != null) {
          contextMessage +=
              ' / ${goals.targetProtein.toStringAsFixed(0)}g target';
        }
        contextMessage += '\n- Carbs: ${summary.carbs.toStringAsFixed(1)}g';
        if (goals != null) {
          contextMessage +=
              ' / ${goals.targetCarbs.toStringAsFixed(0)}g target';
        }
        contextMessage += '\n- Fat: ${summary.fat.toStringAsFixed(1)}g';
        if (goals != null) {
          contextMessage += ' / ${goals.targetFat.toStringAsFixed(0)}g target';
        }
        if (summary.fiber > 0) {
          contextMessage += '\n- Fiber: ${summary.fiber.toStringAsFixed(1)}g';
        }
      }

      if (goals != null) {
        contextMessage += '\n\nMy fitness goals: ${goals.goal}';
        contextMessage += ', target weight: ${goals.targetWeight}kg';
        if (profile != null) {
          contextMessage += ', activity level: ${profile.activityLevel}';
        }
      }

      if (_selectedDayLogs.isNotEmpty) {
        contextMessage += '\n\nMeals eaten today:';
        for (final log in _selectedDayLogs) {
          contextMessage +=
              '\n- ${_logName(log, l10n)} (${log.mealType})';
        }
      }

      contextMessage +=
          '\n\nPlease provide a brief, actionable nutrition tip or recommendation to help me reach my goals. Keep it under 100 words.';
      final response = await _openAIService.sendMessage(contextMessage);

      if (mounted) {
        _showAiTipDialog(
          response,
          requestId: _openAIService.lastRequestId,
          model: _openAIService.lastModel,
        );
      }
    } catch (error) {
      debugPrint('Error getting AI tip: ${error.runtimeType}');
      if (mounted &&
          error is OpenAIServiceException &&
          error.failure == OpenAIFailure.emailUnverified) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.componentsChatMessageBubbleErrorEmailUnverified,
            ),
            action: SnackBarAction(
              label: l10n.componentsChatMessageBubbleOpenAccount,
              onPressed: () => context.push('/settings/account'),
            ),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.screensCalendarFailedToGetAiTip),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingTip = false);
    }
  }

  void _showAiTipDialog(String tip, {String? requestId, String? model}) {
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  AppIcons.sparkles,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(l10n.screensCalendarAiNutritionTip),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tip),
                const SizedBox(height: 12),
                AiGeneratedLabel(
                  trailing: IconButton(
                    tooltip: l10n.componentsAiReportTooltip,
                    iconSize: 18,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: const Icon(AppIcons.flag),
                    onPressed:
                        () => showReportAiSheet(
                          context,
                          messageText: tip,
                          requestId: requestId,
                          model: model,
                        ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.screensCalendarOk),
              ),
            ],
          ),
    );
  }

  // Calendar navigation methods
  void _goToPreviousMonth() {
    setState(() {
      if (_calendarMonth == 0) {
        _calendarMonth = 11;
        _calendarYear--;
      } else {
        _calendarMonth--;
      }
      _updateWeekForMonth();
    });
    _loadCalendarDates(); // Only reload calendar dates, not user profile
  }

  void _goToNextMonth() {
    setState(() {
      if (_calendarMonth == 11) {
        _calendarMonth = 0;
        _calendarYear++;
      } else {
        _calendarMonth++;
      }
      _updateWeekForMonth();
    });
    _loadCalendarDates(); // Only reload calendar dates, not user profile
  }

  void _goToPreviousWeek() {
    setState(() {
      _weekStartDate = DateTime(
        _weekStartDate.year,
        _weekStartDate.month,
        _weekStartDate.day - 7,
      );
      _calendarMonth = _weekStartDate.month - 1;
      _calendarYear = _weekStartDate.year;
    });
    _loadCalendarDates(); // Only reload calendar dates, not user profile
  }

  void _goToNextWeek() {
    setState(() {
      _weekStartDate = DateTime(
        _weekStartDate.year,
        _weekStartDate.month,
        _weekStartDate.day + 7,
      );
      _calendarMonth = _weekStartDate.month - 1;
      _calendarYear = _weekStartDate.year;
    });
    _loadCalendarDates(); // Only reload calendar dates, not user profile
  }

  void _goToToday() {
    final today = DateTime.now();
    setState(() {
      _selectedDate = today;
      _calendarMonth = today.month - 1;
      _calendarYear = today.year;
      _setWeekForDate(today);
    });
    _loadCalendarDates(); // Only reload calendar dates
    _handleDateSelect(today); // Load data for today
  }

  void _updateWeekForMonth() {
    final firstDayOfMonth = DateTime(_calendarYear, _calendarMonth + 1, 1);
    _setWeekForDate(firstDayOfMonth);
  }

  List<DateTime> _generateWeekDays() {
    return List.generate(7, (index) {
      return DateTime(
        _weekStartDate.year,
        _weekStartDate.month,
        _weekStartDate.day + index,
      );
    });
  }

  String _getWeekRangeText() {
    final weekEndDate = _generateWeekDays().last;
    final locale = Localizations.localeOf(context).toString();
    final startFormat =
        _weekStartDate.year != weekEndDate.year
            ? DateFormat.yMMMd(locale)
            : _weekStartDate.month != weekEndDate.month
            ? DateFormat.MMMd(locale)
            : DateFormat.d(locale);
    return '${startFormat.format(_weekStartDate)} – ${DateFormat.yMMMd(locale).format(weekEndDate)}';
  }

  String _getMonthYearText() {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMM(
      locale,
    ).format(DateTime(_calendarYear, _calendarMonth + 1));
  }

  Widget _buildWeekView() {
    final weekDays = _generateWeekDays();
    final today = DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder:
          (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  weekDays.map((date) {
                    final isSelected =
                        date.day == _selectedDate.day &&
                        date.month == _selectedDate.month &&
                        date.year == _selectedDate.year;
                    final isToday =
                        date.day == today.day &&
                        date.month == today.month &&
                        date.year == today.year;
                    final hasLogs = _datesWithLogs.contains(
                      DateTime(date.year, date.month, date.day),
                    );

                    return SizedBox(
                      width:
                          constraints.maxWidth / 7 < 52
                              ? 52
                              : constraints.maxWidth / 7,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Semantics(
                          button: true,
                          selected: isSelected,
                          label:
                              '${DateFormat.yMMMMEEEEd(locale).format(date)}${hasLogs ? ', ${l10n.screensCalendarHasMealsLogged}' : ''}',
                          onTap: () => _handleDateSelect(date),
                          excludeSemantics: true,
                          child: Material(
                            color:
                                isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : isToday
                                    ? Theme.of(
                                      context,
                                    ).colorScheme.primary.withValues(alpha: 0.2)
                                    : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _handleDateSelect(date),
                              child: SizedBox(
                                height: 72,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      DateFormat.E(locale).format(date),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall?.copyWith(
                                        color:
                                            isSelected
                                                ? Theme.of(
                                                  context,
                                                ).colorScheme.onPrimary
                                                : Theme.of(
                                                  context,
                                                ).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      date.day.toString(),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color:
                                            isSelected
                                                ? Theme.of(
                                                  context,
                                                ).colorScheme.onPrimary
                                                : isToday
                                                ? Theme.of(
                                                  context,
                                                ).colorScheme.primary
                                                : Theme.of(
                                                  context,
                                                ).colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (hasLogs)
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color:
                                              isSelected
                                                  ? Theme.of(
                                                    context,
                                                  ).colorScheme.onPrimary
                                                  : Theme.of(
                                                    context,
                                                  ).colorScheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      )
                                    else
                                      const SizedBox(height: 6),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ),
    );
  }

  Widget _buildMealSectionHeader(
    BuildContext context,
    MealType type,
    List<DishLog> logs,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final mealName = type.localizedDisplayName(l10n);
    final calories = logs.fold<double>(0, (sum, log) => sum + log.calories);

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: mealName.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    if (logs.isNotEmpty)
                      TextSpan(
                        text:
                            '  ${calories.round()} '
                            '${l10n.screensCalendarKcalUnit.toUpperCase()}',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
                style: theme.textTheme.labelLarge?.copyWith(letterSpacing: 0.5),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.screensCalendarCopyFromPreviousDay(mealName),
            onPressed: () => _copyMealFromPreviousDay(type),
            icon: Icon(AppIcons.copy, color: colorScheme.onSurfaceVariant),
          ),
          IconButton(
            tooltip: l10n.screensCalendarAddToMeal(mealName),
            onPressed: () => _openLogFood(mealType: type.toJsonValue()),
            icon: Icon(AppIcons.add, color: colorScheme.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildLogItem(BuildContext context, DishLog log) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () => _editLog(log),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _logName(log, l10n).toUpperCase(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          MealType.fromString(
                            log.mealType,
                          ).localizedDisplayName(l10n),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '  |  ',
                          style: TextStyle(
                            color: colorScheme.outline.withValues(alpha: 0.5),
                          ),
                        ),
                        Text(
                          TimeOfDay.fromDateTime(log.loggedAt).format(context),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.9),
                          ),
                        ),
                        Text(
                          '  |  ',
                          style: TextStyle(
                            color: colorScheme.outline.withValues(alpha: 0.5),
                          ),
                        ),
                        Text(
                          '${log.calories.round()} '
                          '${l10n.screensCalendarKcalUnit.toUpperCase()}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: l10n.screensCalendarEntryActions,
                icon: Icon(
                  AppIcons.moreVert,
                  size: 18,
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      _editLog(log);
                    case 'copy_today':
                      _copyLogTo(log, DateTime.now());
                    case 'copy_date':
                      _copyLogToPickedDate(log);
                  }
                },
                itemBuilder:
                    (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(l10n.componentsDishesDishCardEdit),
                      ),
                      PopupMenuItem(
                        value: 'copy_today',
                        child: Text(l10n.screensCalendarCopyToToday),
                      ),
                      PopupMenuItem(
                        value: 'copy_date',
                        child: Text(l10n.screensCalendarCopyToDate),
                      ),
                    ],
              ),
              IconButton(
                onPressed: () => _handleDeleteLog(log),
                tooltip: l10n.screensCalendarDeleteLog,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(
                  AppIcons.close,
                  size: 18,
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      floatingActionButton: _initializationFailed ? null : FloatingActionButton.extended(
        heroTag: 'calendar_log_meal',
        onPressed: _openLogFood,
        tooltip: AppLocalizations.of(context).componentsModalsLogFoodTitle,
        icon: const Icon(AppIcons.add),
        label: Text(AppLocalizations.of(context).componentsModalsLogFoodTitle),
      ),
      body: SafeArea(
        child:
            _initializationFailed
                ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(AppLocalizations.of(context).providersStorageError),
                      TextButton(
                        onPressed: _init,
                        child: Text(
                          AppLocalizations.of(
                            context,
                          ).componentsSharedErrorDisplayRetry,
                        ),
                      ),
                    ],
                  ),
                )
                : _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                  onRefresh: _fetchCalendarData,
                  child: Column(
                    children: [
                      const OfflineBanner(),
                      // Month header
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainer,
                          border: Border(
                            bottom: BorderSide(
                              color: colorScheme.outline.withValues(alpha: 0.2),
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: _goToPreviousMonth,
                              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                              tooltip:
                                  MaterialLocalizations.of(
                                    context,
                                  ).previousMonthTooltip,
                              icon: const Icon(AppIcons.chevronLeft),
                            ),
                            Text(
                              _getMonthYearText(),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: _goToNextMonth,
                              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                              tooltip:
                                  MaterialLocalizations.of(
                                    context,
                                  ).nextMonthTooltip,
                              icon: const Icon(AppIcons.chevronRight),
                            ),
                          ],
                        ),
                      ),

                      // Week view header with Today button
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: _goToPreviousWeek,
                              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                              tooltip:
                                  MaterialLocalizations.of(
                                    context,
                                  ).previousPageTooltip,
                              icon: const Icon(AppIcons.chevronLeft),
                            ),
                            Semantics(
                              button: true,
                              label: MaterialLocalizations.of(context).currentDateLabel,
                              onTap: _goToToday,
                              excludeSemantics: true,
                              child: GestureDetector(
                                onTap: _goToToday,
                                behavior: HitTestBehavior.opaque,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(minHeight: 48),
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colorScheme.surfaceContainer,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            AppIcons.calendar,
                                            size: 16,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            _getWeekRangeText(),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: colorScheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _goToNextWeek,
                              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                              tooltip:
                                  MaterialLocalizations.of(
                                    context,
                                  ).nextPageTooltip,
                              icon: const Icon(AppIcons.chevronRight),
                            ),
                          ],
                        ),
                      ),

                      // Week view
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: _buildWeekView(),
                      ),

                      // Date selector and details
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              children: [
                                if (_habits.streaksEnabled &&
                                    _streak.hasHistory)
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: StreakChip(
                                      summary: _streak,
                                      onTap: _openStreakSheet,
                                    ),
                                  ),
                                if (_isLoadingSummary)
                                  const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(),
                                  ),
                                if (_selectedDaySummary != null &&
                                    _profileLoadFailed)
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: colorScheme.errorContainer,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          ).screensCalendarProfileLoadFailed,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color:
                                                    colorScheme
                                                        .onErrorContainer,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        TextButton(
                                          onPressed: _retryProfileLoad,
                                          style: TextButton.styleFrom(
                                            minimumSize: const Size(48, 48),
                                          ),
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            ).componentsSharedErrorDisplayRetry,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (_selectedDaySummary != null &&
                                    !_profileLoadFailed &&
                                    (_userProfile == null ||
                                        _userProfile!.goals.targetCalories <=
                                            0))
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: colorScheme.surfaceContainer,
                                      border: Border.all(
                                        color: colorScheme.outline.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          ).screensCalendarProfileNudge,
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        TextButton(
                                          onPressed: _openProfile,
                                          style: TextButton.styleFrom(
                                            minimumSize: const Size(48, 48),
                                          ),
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            ).screensCalendarSetUpProfile,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (_selectedDaySummary != null)
                                  MacroSummary(
                                    calories: _selectedDaySummary!.calories,
                                    protein: _selectedDaySummary!.protein,
                                    carbs: _selectedDaySummary!.carbs,
                                    fat: _selectedDaySummary!.fat,
                                    fiber: _selectedDaySummary!.fiber,
                                    caloriesBurned:
                                        _selectedDaySummary!.caloriesBurned,
                                    isCaloriesBurnedEstimated:
                                        _selectedDaySummary!
                                            .isCaloriesBurnedEstimated,
                                    isHealthConnected:
                                        _selectedDaySummary!.isHealthConnected,
                                    calorieTarget:
                                        (_userProfile?.goals.targetCalories ??
                                                    0) >
                                                0
                                            ? _userProfile!.goals.targetCalories
                                            : null,
                                    proteinTarget:
                                        _userProfile?.goals.targetProtein,
                                    carbsTarget:
                                        _userProfile?.goals.targetCarbs,
                                    fatTarget: _userProfile?.goals.targetFat,
                                    fiberTarget:
                                        _userProfile?.goals.targetFiber,
                                    isCollapsible: true,
                                    initiallyExpanded: _isMacroSummaryExpanded,
                                    onAiTipPressed: _getAiTip,
                                    isAiTipLoading: _isGeneratingTip,
                                    selectedDate: _selectedDate,
                                  ),

                                if (_habits.showWaterCard &&
                                    _waterTotalMl != null &&
                                    !_isLoadingSummary)
                                  WaterCard(
                                    totalMl: _waterTotalMl!,
                                    goalMl: _habits.waterGoalMl,
                                    unit: _waterUnit,
                                    onAdd: _addWater,
                                    onCustom: _addCustomWater,
                                    onOpen: _openWater,
                                  ),

                                // Calendar Day Detail
                                if (_hasLoadedDayLogs && !_isLoadingSummary)
                                  CalendarDayDetail(
                                    date: _selectedDate,
                                    logs: _selectedDayLogs,
                                    onLogMeal: _openLogFood,
                                    renderLogItem:
                                        (context, log) =>
                                            _buildLogItem(context, log),
                                    mealSectionHeader: _buildMealSectionHeader,
                                  ),
                                // Add some bottom padding to ensure there's enough space to scroll
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
      ),
    );
  }
}

// Data classes
class CalendarDay {
  final DateTime date;
  final String dayName;
  final bool isToday;
  final bool hasEntries;

  CalendarDay({
    required this.date,
    required this.dayName,
    required this.isToday,
    required this.hasEntries,
  });
}

class FoodEaten {
  final String name;
  final String mealType;
  final double calories;
  final double protein;

  FoodEaten({
    required this.name,
    required this.mealType,
    required this.calories,
    required this.protein,
  });
}
