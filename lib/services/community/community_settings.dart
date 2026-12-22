import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The community switch and small device flags around it. Off by default: the
/// app talks to the showcase only after the user turned the community on.
class CommunitySettings {
  const CommunitySettings();

  static const String enabledKey = 'community_enabled';
  static const String testerCardDismissedKey =
      'community_tester_card_dismissed';

  /// Bumped whenever the switch changes, so the tab bar can rebuild.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  Future<bool> enabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(enabledKey) ?? false;
  }

  Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(enabledKey, value);
    changes.value++;
  }

  Future<bool> testerCardDismissed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(testerCardDismissedKey) ?? false;
  }

  Future<void> dismissTesterCard() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(testerCardDismissedKey, true);
  }
}
