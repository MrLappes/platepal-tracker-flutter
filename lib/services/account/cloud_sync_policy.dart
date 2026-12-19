import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Result of checking whether cloud uploads are currently permitted.
enum CloudUploadDecision {
  /// Network is available and the current connection is allowed for uploads.
  allowed,

  /// No usable network connection; keep working locally and retry later.
  offline,

  /// Only a metered/mobile connection is available and the user has not
  /// allowed mobile data for cloud sync.
  mobileDataBlocked,
}

abstract class ConnectivitySource {
  Future<List<ConnectivityResult>> check();
  Stream<List<ConnectivityResult>> get changes;
}

class PluginConnectivitySource implements ConnectivitySource {
  PluginConnectivitySource({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<List<ConnectivityResult>> check() => _connectivity.checkConnectivity();

  @override
  Stream<List<ConnectivityResult>> get changes =>
      _connectivity.onConnectivityChanged;
}

/// Decides whether the app may upload cloud-dish sync data right now.
///
/// Wi-Fi/ethernet is always allowed. Mobile data is only allowed after the
/// user explicitly opts in. With no connection the app keeps working locally.
class CloudSyncPolicy {
  CloudSyncPolicy({ConnectivitySource? source})
    : _source = source ?? PluginConnectivitySource();

  static const String mobileDataKey = 'platepal_cloud_sync_use_mobile_data';

  final ConnectivitySource _source;

  Future<bool> allowMobileData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(mobileDataKey) ?? false;
  }

  Future<void> setAllowMobileData(bool allowed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(mobileDataKey, allowed);
  }

  Future<CloudUploadDecision> checkUploadAllowed() async {
    final allowMobile = await allowMobileData();
    List<ConnectivityResult> results;
    try {
      results = await _source.check();
    } catch (_) {
      // If the platform cannot report connectivity, do not block the app.
      return CloudUploadDecision.allowed;
    }
    return decide(results, allowMobile);
  }

  static CloudUploadDecision decide(
    List<ConnectivityResult> results,
    bool allowMobileData,
  ) {
    if (results.isEmpty ||
        results.every((result) => result == ConnectivityResult.none)) {
      return CloudUploadDecision.offline;
    }
    final unmetered =
        results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet);
    if (unmetered) return CloudUploadDecision.allowed;
    return allowMobileData
        ? CloudUploadDecision.allowed
        : CloudUploadDecision.mobileDataBlocked;
  }

  Stream<List<ConnectivityResult>> get changes => _source.changes;
}
