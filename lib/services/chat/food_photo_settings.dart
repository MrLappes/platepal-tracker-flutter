import 'package:shared_preferences/shared_preferences.dart';

/// Device side of the food photo model trial: what the account says about
/// access, and the user's own switch.
class FoodPhotoSettings {
  const FoodPhotoSettings();

  /// What `/auth/me` last said (`food_photo`). Missing means no access.
  static const String allowedKey = 'platepal_food_photo';

  /// The user's switch; on unless turned off.
  static const String enabledKey = 'food_photo_enabled';

  Future<void> rememberAllowed(bool allowed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(allowedKey, allowed);
  }

  Future<bool> allowed() async {
    final prefs = await SharedPreferences.getInstance();
    return _bool(prefs, allowedKey) ?? false;
  }

  Future<bool> enabled() async {
    final prefs = await SharedPreferences.getInstance();
    return _bool(prefs, enabledKey) ?? true;
  }

  Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(enabledKey, value);
  }

  /// Whether a photo message goes to the food photo model.
  Future<bool> active() async => await allowed() && await enabled();

  /// What belongs to the signed-in account must not outlive the session.
  static Future<void> forget(SharedPreferences prefs) async {
    await prefs.remove(allowedKey);
    await prefs.remove(enabledKey);
  }

  /// A damaged stored value counts as missing.
  static bool? _bool(SharedPreferences prefs, String key) {
    final value = prefs.get(key);
    return value is bool ? value : null;
  }
}
