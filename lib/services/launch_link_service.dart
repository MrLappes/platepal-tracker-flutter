import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The `platepaltracker://` link that started the app, read from the launch
/// intent through a small Android channel.
///
/// Flutter's own cold-start routing loses the host of these links, so the app
/// asks the platform directly. Null when the app was not opened by a link, on
/// other platforms and in tests.
class LaunchLinkService {
  const LaunchLinkService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.platepal.platepaltracker/launch_link';

  final MethodChannel _channel;

  Future<String?> initialLink() async {
    try {
      return await _channel.invokeMethod<String>('initialLink');
    } on MissingPluginException {
      return null;
    } on PlatformException catch (error) {
      debugPrint('Launch link unavailable: ${error.code}');
      return null;
    }
  }
}
