import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/services/account/cloud_sync_policy.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Source implements ConnectivitySource {
  _Source(this.results);

  List<ConnectivityResult> results;
  final StreamController<List<ConnectivityResult>> controller =
      StreamController<List<ConnectivityResult>>.broadcast();

  @override
  Future<List<ConnectivityResult>> check() async => results;

  @override
  Stream<List<ConnectivityResult>> get changes => controller.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('allows Wi-Fi and ethernet without mobile data', () {
    expect(
      CloudSyncPolicy.decide([ConnectivityResult.wifi], false),
      CloudUploadDecision.allowed,
    );
    expect(
      CloudSyncPolicy.decide([ConnectivityResult.ethernet], false),
      CloudUploadDecision.allowed,
    );
  });

  test('blocks mobile data by default and allows it after opt-in', () {
    expect(
      CloudSyncPolicy.decide([ConnectivityResult.mobile], false),
      CloudUploadDecision.mobileDataBlocked,
    );
    expect(
      CloudSyncPolicy.decide([ConnectivityResult.mobile], true),
      CloudUploadDecision.allowed,
    );
  });

  test('reports offline with no connection', () async {
    final source = _Source([ConnectivityResult.none]);
    final policy = CloudSyncPolicy(source: source);
    expect(await policy.checkUploadAllowed(), CloudUploadDecision.offline);
    expect(
      CloudSyncPolicy.decide(const [], false),
      CloudUploadDecision.offline,
    );
  });

  test('persists the mobile-data preference', () async {
    final source = _Source([ConnectivityResult.mobile]);
    final policy = CloudSyncPolicy(source: source);
    expect(await policy.allowMobileData(), isFalse);
    expect(
      await policy.checkUploadAllowed(),
      CloudUploadDecision.mobileDataBlocked,
    );
    await policy.setAllowMobileData(true);
    expect(await policy.allowMobileData(), isTrue);
    expect(await policy.checkUploadAllowed(), CloudUploadDecision.allowed);
    await source.controller.close();
  });
}
