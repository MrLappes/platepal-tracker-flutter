import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../components/ui/low_calorie_target_warning.dart';
import '../../models/user_profile.dart';
import '../../providers/locale_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/health_service.dart';
import '../../services/onboarding_service.dart';
import '../../themes/app_icons.dart';
import '../../utils/number_parsing.dart';
import '../../utils/nutrition_calculator.dart';
import '../../widgets/brand/tilli.dart';

/// Steps in order. The health step only exists where Health Connect or
/// Apple Health can be used.
enum OnboardingStep {
  welcome,
  prefs,
  about,
  body,
  health,
  ai,
  platepal,
  finish,
}

/// Called when the user leaves the last step; [logFirstMeal] when they
/// chose "Log your first meal".
typedef OnboardingFinished = void Function({required bool logFirstMeal});

Future<bool> _defaultConnectHealth() async {
  final health = HealthService();
  if (!await health.isHealthDataAvailable()) return false;
  return health.connectToHealth();
}

/// First-launch introduction: what the app is, language and theme, profile
/// basics for the targets (all skippable), optional Health Connect, how AI
/// works (consent stays with the first AI use), PlatePal, and a summary.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
    required this.saveProfile,
    this.profileId = 'default',
    this.initialProfile,
    this.replay = false,
    this.connectHealth,
    this.showHealthStep,
  });

  final OnboardingFinished onFinished;

  /// Persists the profile built from the basics.
  final Future<void> Function(UserProfile profile) saveProfile;
  final String profileId;

  /// Prefills the basics when the intro is replayed.
  final UserProfile? initialProfile;

  /// Replayed from the menu: the finish step offers "Done" only.
  final bool replay;
  final Future<bool> Function()? connectHealth;

  /// Defaults to Android and iOS.
  final bool? showHealthStep;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  final _aboutForm = GlobalKey<FormState>();
  final _bodyForm = GlobalKey<FormState>();
  late final TextEditingController _age;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late String _gender;
  late String _activity;
  late String _goal;
  late String _unit;
  int _index = 0;
  bool _saving = false;
  UserProfile? _saved;
  bool? _healthConnected;
  bool _connectingHealth = false;

  late final List<OnboardingStep> _steps = [
    for (final step in OnboardingStep.values)
      if (step != OnboardingStep.health || _healthAvailable) step,
  ];

  bool get _healthAvailable =>
      widget.showHealthStep ??
      (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS));

  String get _healthName =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? 'Apple Health'
          : 'Health Connect';

  @override
  void initState() {
    super.initState();
    final p = widget.initialProfile;
    _unit = p?.preferredUnit == 'imperial' ? 'imperial' : 'metric';
    final imperial = _unit == 'imperial';
    String fmt(double v) => v.round().toString();
    _age = TextEditingController(text: p == null ? '' : '${p.age}');
    _height = TextEditingController(
      text: p == null ? '' : fmt(imperial ? p.height / 2.54 : p.height),
    );
    _weight = TextEditingController(
      text: p == null ? '' : fmt(imperial ? p.weight * 2.2046 : p.weight),
    );
    final gender = p?.gender.toLowerCase();
    _gender = gender == 'male' || gender == 'female' ? gender! : 'other';
    _activity = p?.activityLevel ?? 'moderately_active';
    const goals = [
      'lose_weight',
      'maintain_weight',
      'gain_weight',
      'build_muscle',
    ];
    _goal = goals.contains(p?.goals.goal) ? p!.goals.goal : 'maintain_weight';
  }

  @override
  void dispose() {
    _pages.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    FocusScope.of(context).unfocus();
    setState(() => _index = index);
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _next() => _goTo(_index + 1);

  void _back() {
    if (_index > 0) _goTo(_index - 1);
  }

  /// Skipping the profile basics leaves the profile untouched.
  void _skipProfile() {
    _saved = null;
    _goTo(_steps.indexOf(OnboardingStep.body) + 1);
  }

  double? _metricHeight() {
    final v = parseLocalizedDouble(_height.text);
    if (v == null) return null;
    return _unit == 'metric' ? v : v * 2.54;
  }

  double? _metricWeight() {
    final v = parseLocalizedDouble(_weight.text);
    if (v == null) return null;
    return _unit == 'metric' ? v : v / 2.2046;
  }

  Future<void> _saveBasics() async {
    if (!(_bodyForm.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final profile = buildOnboardingProfile(
      OnboardingBasics(
        age: int.parse(_age.text.trim()),
        gender: _gender,
        heightCm: _metricHeight()!,
        weightKg: _metricWeight()!,
        activityLevel: _activity,
        goal: _goal,
        preferredUnit: _unit,
      ),
      id: widget.profileId,
      now: DateTime.now(),
      existing: widget.initialProfile,
    );
    setState(() => _saving = true);
    try {
      await widget.saveProfile(profile);
      if (!mounted) return;
      _saved = profile;
      _next();
    } catch (error) {
      debugPrint('Saving the onboarding profile failed: ${error.runtimeType}');
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.onboardingSaveFailed)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _connectHealth() async {
    setState(() => _connectingHealth = true);
    bool connected;
    try {
      connected = await (widget.connectHealth ?? _defaultConnectHealth)();
    } catch (error) {
      debugPrint('Health connection failed: ${error.runtimeType}');
      connected = false;
    }
    if (!mounted) return;
    setState(() {
      _connectingHealth = false;
      _healthConnected = connected;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: _index == 0 && widget.replay,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _topBar(context, l10n),
              Expanded(
                child: PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final step in _steps) _page(context, l10n, step),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child:
                _index > 0
                    ? IconButton(
                      tooltip: l10n.onboardingBack,
                      onPressed: _back,
                      icon: const Icon(AppIcons.arrowBack),
                    )
                    : widget.replay
                    ? IconButton(
                      tooltip:
                          MaterialLocalizations.of(context).closeButtonTooltip,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(AppIcons.close),
                    )
                    : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              label: l10n.onboardingStepLabel(_index + 1, _steps.length),
              excludeSemantics: true,
              child: Row(
                children: [
                  for (var i = 0; i < _steps.length; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: Container(
                        height: 4,
                        color:
                            i <= _index
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _page(
    BuildContext context,
    AppLocalizations l10n,
    OnboardingStep step,
  ) {
    switch (step) {
      case OnboardingStep.welcome:
        return _welcome(context, l10n);
      case OnboardingStep.prefs:
        return _prefs(context, l10n);
      case OnboardingStep.about:
        return _about(context, l10n);
      case OnboardingStep.body:
        return _body(context, l10n);
      case OnboardingStep.health:
        return _health(context, l10n);
      case OnboardingStep.ai:
        return _ai(context, l10n);
      case OnboardingStep.platepal:
        return _platepal(context, l10n);
      case OnboardingStep.finish:
        return _finish(context, l10n);
    }
  }

  /// A scrollable step with a heading and the buttons pinned below, so it
  /// works with large text.
  Widget _scaffoldStep(
    BuildContext context, {
    Widget? hero,
    required String title,
    String? body,
    required List<Widget> children,
    required List<Widget> actions,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hero != null) ...[
                      Center(child: hero),
                      const SizedBox(height: 16),
                    ],
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    if (body != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        body,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, action) in actions.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  action,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _primary(String label, VoidCallback? onPressed) => FilledButton(
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    onPressed: onPressed,
    child: Text(label.toUpperCase()),
  );

  Widget _secondary(String label, VoidCallback? onPressed) => TextButton(
    style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    onPressed: onPressed,
    child: Text(label),
  );

  Widget _fact(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 8),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
    ),
  );

  Widget _chips<T>(
    List<(T, String)> options,
    T selected,
    ValueChanged<T> onSelected,
  ) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (value, label) in options)
        ChoiceChip(
          label: Text(label),
          selected: value == selected,
          onSelected: (_) => onSelected(value),
        ),
    ],
  );

  Widget _welcome(BuildContext context, AppLocalizations l10n) => _scaffoldStep(
    context,
    hero: const Tilli(pose: TilliPose.wave, size: 180),
    title: l10n.onboardingWelcomeTitle,
    body: l10n.onboardingWelcomeBody,
    children: [
      _fact(context, AppIcons.lock, l10n.onboardingWelcomeLocal),
      _fact(context, AppIcons.personCircle, l10n.onboardingWelcomeNoAccount),
      _fact(context, AppIcons.sparkles, l10n.onboardingWelcomeAiOnTap),
    ],
    actions: [_primary(l10n.onboardingStart, _next)],
  );

  Widget _prefs(BuildContext context, AppLocalizations l10n) {
    final locale = context.watch<LocaleProvider>();
    final theme = context.watch<ThemeProvider>();
    return _scaffoldStep(
      context,
      title: l10n.onboardingPrefsTitle,
      body: l10n.onboardingPrefsBody,
      children: [
        _label(context, l10n.screensMenuLanguage),
        _chips<String>(
          [
            ('system', l10n.screensMenuSystemDefault),
            ('en', 'English'),
            ('de', 'Deutsch'),
            ('es', 'Español'),
          ],
          locale.selectedLocale?.languageCode ?? 'system',
          (code) => locale.setLocale(code == 'system' ? null : Locale(code)),
        ),
        const SizedBox(height: 16),
        _label(context, l10n.screensMenuTheme),
        _chips<ThemePreference>(
          [
            (ThemePreference.dark, l10n.screensMenuDark),
            (ThemePreference.light, l10n.screensMenuLight),
            (ThemePreference.system, l10n.screensMenuSystem),
          ],
          theme.themePreference,
          theme.setThemePreference,
        ),
      ],
      actions: [_primary(l10n.onboardingNext, _next)],
    );
  }

  Widget _radioTiles(
    List<(String, String, String)> options,
    String selected,
    ValueChanged<String> onSelected,
  ) => RadioGroup<String>(
    groupValue: selected,
    onChanged: (v) {
      if (v != null) onSelected(v);
    },
    child: Column(
      children: [
        for (final (value, title, hint) in options)
          RadioListTile<String>(
            value: value,
            contentPadding: EdgeInsets.zero,
            title: Text(title),
            subtitle: Text(hint),
          ),
      ],
    ),
  );

  Widget _about(BuildContext context, AppLocalizations l10n) => _scaffoldStep(
    context,
    hero: const Tilli(pose: TilliPose.stretch, size: 96),
    title: l10n.onboardingAboutTitle,
    body: l10n.onboardingAboutBody,
    children: [
      Form(
        key: _aboutForm,
        child: TextFormField(
          controller: _age,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.onboardingAge),
          validator:
              (v) =>
                  OnboardingBasics.validAge(int.tryParse(v?.trim() ?? ''))
                      ? null
                      : l10n.screensSettingsImportProfileCompletionAgeRange,
        ),
      ),
      const SizedBox(height: 8),
      _label(context, l10n.onboardingSex),
      _chips<String>(
        [
          ('female', l10n.onboardingSexFemale),
          ('male', l10n.onboardingSexMale),
          ('other', l10n.onboardingSexUnspecified),
        ],
        _gender,
        (v) => setState(() => _gender = v),
      ),
      const SizedBox(height: 4),
      Text(
        l10n.onboardingSexHelp,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
      _label(context, l10n.onboardingActivity),
      _radioTiles(
        [
          (
            'sedentary',
            l10n.onboardingActivitySedentary,
            l10n.onboardingActivitySedentaryHint,
          ),
          (
            'lightly_active',
            l10n.onboardingActivityLight,
            l10n.onboardingActivityLightHint,
          ),
          (
            'moderately_active',
            l10n.onboardingActivityModerate,
            l10n.onboardingActivityModerateHint,
          ),
          (
            'very_active',
            l10n.onboardingActivityVery,
            l10n.onboardingActivityVeryHint,
          ),
          (
            'extra_active',
            l10n.onboardingActivityExtra,
            l10n.onboardingActivityExtraHint,
          ),
        ],
        _activity,
        (v) => setState(() => _activity = v),
      ),
      _label(context, l10n.onboardingGoal),
      _radioTiles(
        [
          (
            'maintain_weight',
            l10n.onboardingGoalMaintain,
            l10n.onboardingGoalMaintainHint,
          ),
          ('lose_weight', l10n.onboardingGoalLose, l10n.onboardingGoalLoseHint),
          ('gain_weight', l10n.onboardingGoalGain, l10n.onboardingGoalGainHint),
          (
            'build_muscle',
            l10n.onboardingGoalMuscle,
            l10n.onboardingGoalMuscleHint,
          ),
        ],
        _goal,
        (v) => setState(() => _goal = v),
      ),
    ],
    actions: [
      _primary(l10n.onboardingNext, () {
        if (_aboutForm.currentState?.validate() ?? false) _next();
      }),
      _secondary(l10n.onboardingSkip, _skipProfile),
    ],
  );

  /// Weight entry: plain, without the mascot ("cute stops at safety").
  Widget _body(BuildContext context, AppLocalizations l10n) {
    final metric = _unit == 'metric';
    return _scaffoldStep(
      context,
      title: l10n.onboardingBodyTitle,
      body: l10n.onboardingBodyBody,
      children: [
        _chips<String>(
          [
            ('metric', l10n.onboardingUnitsMetric),
            ('imperial', l10n.onboardingUnitsImperial),
          ],
          _unit,
          (v) => setState(() => _unit = v),
        ),
        const SizedBox(height: 16),
        Form(
          key: _bodyForm,
          child: Column(
            children: [
              TextFormField(
                key: const ValueKey('onboarding-height'),
                controller: _height,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [decimalInputFormatter],
                decoration: InputDecoration(
                  labelText:
                      metric
                          ? l10n.onboardingHeightCm
                          : l10n.onboardingHeightIn,
                ),
                validator:
                    (_) =>
                        OnboardingBasics.validHeightCm(_metricHeight())
                            ? null
                            : metric
                            ? l10n
                                .screensSettingsImportProfileCompletionHeightRange
                            : l10n
                                .screensSettingsProfileSettingsImperialHeightRange,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('onboarding-weight'),
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [decimalInputFormatter],
                decoration: InputDecoration(
                  labelText:
                      metric
                          ? l10n.onboardingWeightKg
                          : l10n.onboardingWeightLb,
                ),
                validator:
                    (_) =>
                        OnboardingBasics.validWeightKg(_metricWeight())
                            ? null
                            : metric
                            ? l10n
                                .screensSettingsImportProfileCompletionWeightRange
                            : l10n
                                .screensSettingsProfileSettingsImperialWeightRange,
              ),
            ],
          ),
        ),
      ],
      actions: [
        _primary(l10n.onboardingNext, _saving ? null : _saveBasics),
        _secondary(l10n.onboardingSkip, _saving ? null : _skipProfile),
      ],
    );
  }

  /// Health permission rationale: plain, without the mascot.
  Widget _health(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final connected = _healthConnected;
    return _scaffoldStep(
      context,
      title: l10n.onboardingHealthTitle(_healthName),
      body: l10n.onboardingHealthBody(_healthName),
      children: [
        _fact(context, AppIcons.flame, l10n.onboardingHealthReads),
        _fact(context, AppIcons.upload, l10n.onboardingHealthWrites),
        Text(
          l10n.onboardingHealthNothingElse,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (connected != null) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: _fact(
              context,
              connected ? AppIcons.checkCircle : AppIcons.info,
              connected
                  ? l10n.onboardingHealthConnected(_healthName)
                  : l10n.onboardingHealthFailed,
            ),
          ),
        ],
      ],
      actions: [
        if (connected == true)
          _primary(l10n.onboardingNext, _next)
        else ...[
          _primary(
            l10n.onboardingHealthConnect(_healthName),
            _connectingHealth ? null : _connectHealth,
          ),
          _secondary(l10n.onboardingSkip, _connectingHealth ? null : _next),
        ],
      ],
    );
  }

  /// How AI works. Only explains: consent stays with the consent sheet at
  /// the first AI use. No mascot next to AI disclosure.
  Widget _ai(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    Widget option(IconData icon, String title, String hint) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(hint, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
    return _scaffoldStep(
      context,
      title: l10n.onboardingAiTitle,
      body: l10n.onboardingAiBody,
      children: [
        option(
          AppIcons.key,
          l10n.onboardingAiOwnKey,
          l10n.onboardingAiOwnKeyHint,
        ),
        option(
          AppIcons.personCircle,
          l10n.onboardingAiAccount,
          l10n.onboardingAiAccountHint,
        ),
        _fact(context, AppIcons.shieldInfo, l10n.onboardingAiConsent),
        Text(
          l10n.onboardingAiLater,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
      actions: [_primary(l10n.onboardingNext, _next)],
    );
  }

  Widget _platepal(BuildContext context, AppLocalizations l10n) =>
      _scaffoldStep(
        context,
        hero: const Tilli(pose: TilliPose.share, size: 120),
        title: l10n.onboardingPlatePalTitle,
        body: l10n.onboardingPlatePalBody,
        children: const [],
        actions: [_primary(l10n.onboardingNext, _next)],
      );

  Widget _finish(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final goals = _saved?.goals;
    final low = goals != null && isLowCalorieTarget(goals.targetCalories);
    String n(double v) => formatDecimal(v, locale, fractionDigits: 0);
    Widget tile(IconData icon, String label, String value) => Expanded(
      child: Semantics(
        label: '$label $value',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(height: 6),
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
    return _scaffoldStep(
      context,
      // No mascot next to a low-target warning.
      hero: low ? null : const Tilli(pose: TilliPose.fork, size: 140),
      title:
          goals == null
              ? l10n.onboardingFinishSkippedTitle
              : l10n.onboardingFinishTitle,
      body:
          goals == null
              ? l10n.onboardingFinishSkippedBody
              : l10n.onboardingFinishBody,
      children: [
        if (goals != null) ...[
          Text(
            l10n.onboardingFinishPerDay.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            container: true,
            child: Text(
              l10n.onboardingFinishKcal(n(goals.targetCalories)),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              tile(
                AppIcons.dumbbell,
                l10n.componentsCalendarMacroSummaryProtein,
                l10n.onboardingFinishGrams(n(goals.targetProtein)),
              ),
              const SizedBox(width: 8),
              tile(
                AppIcons.wheat,
                l10n.componentsCalendarMacroSummaryCarbs,
                l10n.onboardingFinishGrams(n(goals.targetCarbs)),
              ),
              const SizedBox(width: 8),
              tile(
                AppIcons.drop,
                l10n.componentsCalendarMacroSummaryFat,
                l10n.onboardingFinishGrams(n(goals.targetFat)),
              ),
            ],
          ),
          LowCalorieTargetWarning(
            calories: goals.targetCalories,
            padding: const EdgeInsets.only(top: 16),
          ),
        ],
      ],
      actions:
          widget.replay
              ? [
                _primary(
                  l10n.onboardingFinishDone,
                  () => widget.onFinished(logFirstMeal: false),
                ),
              ]
              : [
                _primary(
                  l10n.onboardingFinishLogFirst,
                  () => widget.onFinished(logFirstMeal: true),
                ),
                _secondary(
                  l10n.onboardingFinishGoToApp,
                  () => widget.onFinished(logFirstMeal: false),
                ),
              ],
    );
  }
}
