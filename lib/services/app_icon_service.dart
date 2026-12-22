import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The launcher icons PlatePal Tracker can wear. Names match the aliases in
/// AppIconSwitcher.kt and AndroidManifest.xml; pictures come from tool/app_icons.
enum AppIconChoice {
  classic('assets/icons/icon.png'),
  neon('assets/app_icons/neon.png'),
  beast('assets/app_icons/beast.png'),
  ninja('assets/app_icons/ninja.png'),
  lift('assets/app_icons/lift.png'),
  pixel('assets/app_icons/pixel.png');

  const AppIconChoice(this.preview);

  /// Asset shown in the picker.
  final String preview;
}

/// Reads and changes the launcher icon. Android only.
abstract final class AppIconService {
  static const MethodChannel channel = MethodChannel('platepal_tracker/app_icon');

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// The chosen icon, including one that is applied when the app is left.
  static Future<AppIconChoice> current() async {
    final String? id = await channel.invokeMethod<String>('current');
    return AppIconChoice.values.asNameMap()[id] ?? AppIconChoice.classic;
  }

  /// Takes effect as soon as the app goes to the background.
  static Future<void> select(AppIconChoice choice) =>
      channel.invokeMethod<void>('select', choice.name);
}
