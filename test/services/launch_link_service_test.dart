import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/services/launch_link_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(LaunchLinkService.channelName);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('returns the link the platform reports', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (call) async =>
              call.method == 'initialLink'
                  ? 'platepaltracker://connect-platepal'
                  : null,
        );
    expect(
      await const LaunchLinkService().initialLink(),
      'platepaltracker://connect-platepal',
    );
  });

  test('is null without a platform implementation', () async {
    expect(await const LaunchLinkService().initialLink(), isNull);
  });

  test('is null when the platform fails', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (call) async => throw PlatformException(code: 'broken'),
        );
    expect(await const LaunchLinkService().initialLink(), isNull);
  });
}
