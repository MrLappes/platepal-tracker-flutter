import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/user_profile.dart';
import '../../services/onboarding_service.dart';
import '../../services/storage/user_profile_service.dart';
import '../../services/user_session_service.dart';
import 'onboarding_screen.dart';

/// Builds the app's home after onboarding; [logFirstMeal] opens the log
/// sheet on the diary.
typedef OnboardingHomeBuilder =
    Widget Function(BuildContext context, {required bool logFirstMeal});

Future<void> _saveProfile(UserProfile profile) async {
  await UserProfileService().saveUserProfile(profile);
}

Future<String> _currentUserId() async =>
    UserSessionService(
      await SharedPreferences.getInstance(),
    ).getCurrentUserId();

/// The `/` route: shows onboarding on first launch, otherwise [home].
///
/// It is a widget instead of a redirect on purpose: a PlatePal import link
/// (`/import-dish`, a child route of `/`) that opens the app before
/// onboarding is pushed on top of this gate, so the import is shown first
/// and onboarding is still there after it is closed.
class OnboardingGate extends StatefulWidget {
  const OnboardingGate({
    super.key,
    required this.home,
    this.service,
    this.saveProfile,
    this.connectHealth,
    this.showHealthStep,
  });

  final OnboardingHomeBuilder home;
  final OnboardingService? service;
  final Future<void> Function(UserProfile profile)? saveProfile;
  final Future<bool> Function()? connectHealth;
  final bool? showHealthStep;

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  late final OnboardingService _service = widget.service ?? OnboardingService();
  bool? _show;
  String _profileId = 'default';
  bool _logFirstMeal = false;

  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    bool show;
    try {
      show = await _service.shouldShow();
      if (show) _profileId = await _currentUserId();
    } catch (error) {
      debugPrint('Onboarding check failed: ${error.runtimeType}');
      show = false;
    }
    if (mounted) setState(() => _show = show);
  }

  Future<void> _finish({required bool logFirstMeal}) async {
    try {
      await _service.markCompleted();
    } catch (error) {
      debugPrint('Saving onboarding state failed: ${error.runtimeType}');
    }
    if (!mounted) return;
    setState(() {
      _show = false;
      _logFirstMeal = logFirstMeal;
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_show) {
      case null:
        return const Scaffold(body: SizedBox.shrink());
      case true:
        return OnboardingScreen(
          profileId: _profileId,
          saveProfile: widget.saveProfile ?? _saveProfile,
          connectHealth: widget.connectHealth,
          showHealthStep: widget.showHealthStep,
          onFinished: _finish,
        );
      case false:
        return widget.home(context, logFirstMeal: _logFirstMeal);
    }
  }
}

/// `/onboarding`: the intro replayed from the menu, prefilled with the
/// current profile. Closing or finishing returns to the menu.
class OnboardingReplayScreen extends StatefulWidget {
  const OnboardingReplayScreen({super.key});

  @override
  State<OnboardingReplayScreen> createState() => _OnboardingReplayScreenState();
}

class _OnboardingReplayScreenState extends State<OnboardingReplayScreen> {
  bool _loaded = false;
  UserProfile? _profile;
  String _profileId = 'default';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _profileId = await _currentUserId();
      _profile = await UserProfileService().getUserProfile(_profileId);
    } catch (error) {
      debugPrint(
        'Loading the profile for the intro failed: ${error.runtimeType}',
      );
    }
    if (mounted) setState(() => _loaded = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const Scaffold(body: SizedBox.shrink());
    return OnboardingScreen(
      replay: true,
      profileId: _profileId,
      initialProfile: _profile,
      saveProfile: _saveProfile,
      onFinished: ({required bool logFirstMeal}) => Navigator.of(context).pop(),
    );
  }
}
