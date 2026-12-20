package com.platepal.platepaltracker

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Android 15 enforces edge-to-edge for apps targeting SDK 35. Enabling it
        // explicitly keeps the same layout on older Android versions instead of
        // letting content jump when the device is upgraded.
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Opens this app's page in the system settings, e.g. to allow the camera.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_SETTINGS_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "open") {
                    val intent = Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", packageName, null),
                    )
                    try {
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun getInitialRoute(): String? =
        when (intent?.action) {
            "androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE",
            "android.intent.action.VIEW_PERMISSION_USAGE" -> "/privacy"
            else -> super.getInitialRoute()
        }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // Warm start: the Health Connect rationale must still show the policy.
        if (isHealthRationale(intent.action)) {
            flutterEngine?.navigationChannel?.pushRoute("/privacy")
        }
    }

    private fun isHealthRationale(action: String?) =
        action == "androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE" ||
            action == "android.intent.action.VIEW_PERMISSION_USAGE"

    private companion object {
        const val APP_SETTINGS_CHANNEL = "com.platepal.platepaltracker/app_settings"
    }
}
