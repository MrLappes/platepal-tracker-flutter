package com.platepal.platepaltracker

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import androidx.activity.enableEdgeToEdge
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.StandardIntegrityManager.PrepareIntegrityTokenRequest
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityToken
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityTokenProvider
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityTokenRequest
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Android 15 enforces edge-to-edge for apps targeting SDK 35. Enabling it
        // explicitly keeps the same layout on older Android versions instead of
        // letting content jump when the device is upgraded.
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }

    private var integrityProvider: StandardIntegrityTokenProvider? = null
    private var integrityProject: Long = 0L

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, INTEGRITY_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "requestToken") requestIntegrityToken(call, result)
                else result.notImplemented()
            }
        // The platepaltracker:// link that started the app, if any.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LAUNCH_LINK_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "initialLink") {
                    val link = intent?.data
                    val isPlatePalLink =
                        intent?.action == Intent.ACTION_VIEW && link?.scheme == "platepaltracker"
                    result.success(if (isPlatePalLink) link.toString() else null)
                } else {
                    result.notImplemented()
                }
            }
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

    /**
     * Standard Play Integrity request bound to the request hash the app computed.
     * Any failure (no Google Play, emulator, network) answers null: the server
     * decides whether a missing token is acceptable.
     */
    private fun requestIntegrityToken(call: MethodCall, result: MethodChannel.Result) {
        val project = call.argument<Number>("cloudProjectNumber")?.toLong()
        val hash = call.argument<String>("requestHash")
        if (project == null || hash.isNullOrEmpty()) {
            result.success(null)
            return
        }
        try {
            val provider = integrityProvider
            if (provider != null && integrityProject == project) {
                requestWith(provider, hash, result)
                return
            }
            IntegrityManagerFactory.createStandard(applicationContext)
                .prepareIntegrityToken(
                    PrepareIntegrityTokenRequest.builder()
                        .setCloudProjectNumber(project)
                        .build()
                )
                .addOnSuccessListener { prepared ->
                    integrityProvider = prepared
                    integrityProject = project
                    requestWith(prepared, hash, result)
                }
                .addOnFailureListener { result.success(null) }
        } catch (e: Exception) {
            result.success(null)
        }
    }

    private fun requestWith(
        provider: StandardIntegrityTokenProvider,
        hash: String,
        result: MethodChannel.Result,
    ) {
        provider
            .request(StandardIntegrityTokenRequest.builder().setRequestHash(hash).build())
            .addOnSuccessListener { token: StandardIntegrityToken -> result.success(token.token()) }
            .addOnFailureListener {
                // A stale provider is rebuilt on the next request.
                integrityProvider = null
                result.success(null)
            }
    }

    override fun getInitialRoute(): String? {
        if (isHealthRationale(intent?.action)) return "/privacy"
        // Cold start from a PlatePal link: hand the whole link to the router.
        // The embedding's own route would drop the host (import-dish,
        // connect-platepal), and the router could not tell the links apart.
        val link = intent?.data
        if (intent?.action == Intent.ACTION_VIEW && link?.scheme == "platepaltracker") {
            return link.toString()
        }
        return super.getInitialRoute()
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
        const val INTEGRITY_CHANNEL = "com.platepal.platepaltracker/integrity"
        const val LAUNCH_LINK_CHANNEL = "com.platepal.platepaltracker/launch_link"
        const val APP_SETTINGS_CHANNEL = "com.platepal.platepaltracker/app_settings"
    }
}
