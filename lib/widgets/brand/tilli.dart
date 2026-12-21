import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Poses of the PlatePal Tracker mascot. Each pose maps to one SVG under
/// `assets/mascot/` (light surfaces) and `assets/mascot/dark/` (die-cut
/// variant for dark surfaces).
///
/// Never show Tilli on allergen, AI notice/consent/report, medical, weight or
/// body-fat entry, low-target warning, delete-account, legal, consent or
/// data-loss screens ("cute stops at safety").
enum TilliPose {
  /// Onboarding, sign-in welcome.
  wave('tilli_wave'),

  /// Import finished, account created, backup restored.
  cheer('tilli_cheer'),

  /// Favourite added.
  love('tilli_love'),

  /// No search results.
  search('tilli_search'),

  /// Empty chat history, nothing planned.
  sleepy('tilli_sleepy'),

  /// Recoverable errors.
  oops('tilli_oops'),

  /// Plant-based preference.
  vegan('tilli_vegan'),

  /// Empty meals list, empty day.
  fork('tilli_fork'),

  /// Scanner intro, camera permission, unknown product.
  scan('tilli_scan'),

  /// Hydration.
  water('tilli_water'),

  /// Activity, Health Connect connected.
  stretch('tilli_stretch'),

  /// Steps and active energy.
  move('tilli_move'),

  /// Statistics empty state.
  chart('tilli_chart'),

  /// AI chat welcome and working.
  think('tilli_think'),

  /// Own target set or reached (never for weight).
  goal('tilli_goal'),

  /// Empty past day.
  calm('tilli_calm'),

  /// Empty calendar, future day.
  calendar('tilli_calendar'),

  /// No connection, signed out.
  offline('tilli_offline'),

  /// The bridge to PlatePal.
  share('tilli_share'),

  /// Chat persona: professional nutritionist.
  expert('tilli_expert'),

  /// Chat persona: casual gym bro.
  lift('tilli_lift'),

  /// Chat persona: Angry Greg.
  shaker('tilli_shaker'),

  /// Chat persona: very angry bro.
  rage('tilli_rage');

  const TilliPose(this.asset);

  final String asset;

  String get lightPath => 'assets/mascot/$asset.svg';
  String get darkPath => 'assets/mascot/dark/$asset.svg';

  String pathFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkPath : lightPath;
}

/// The mascot Tilli. Picks the light or die-cut dark artwork from the theme.
///
/// Decorative by default (hidden from screen readers): the text next to her
/// says what is shown. Pass [semanticLabel] only when it does not. The 320 ms
/// pop-in is skipped when the platform asks for reduced motion.
class Tilli extends StatelessWidget {
  const Tilli({
    super.key,
    this.pose = TilliPose.wave,
    this.size = 160,
    this.semanticLabel,
    this.animate = true,
  });

  final TilliPose pose;
  final double size;
  final String? semanticLabel;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final Widget image = SvgPicture.asset(
      pose.pathFor(Theme.of(context).brightness),
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
    final bool still = !animate || MediaQuery.disableAnimationsOf(context);
    if (still) return image;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutQuart,
      builder:
          (BuildContext context, double t, Widget? child) => Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.scale(scale: 0.9 + 0.1 * t, child: child),
          ),
      child: image,
    );
  }
}
