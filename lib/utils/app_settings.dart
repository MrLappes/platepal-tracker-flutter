import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const MethodChannel _channel = MethodChannel(
  'com.platepal.platepaltracker/app_settings',
);

/// Opens this app's page in the system settings (to allow a denied
/// permission). Returns whether a settings screen was opened.
Future<bool> openAppSettings() async {
  try {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _channel.invokeMethod<bool>('open') ?? false;
    }
    return await launchUrl(Uri.parse('app-settings:'));
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
