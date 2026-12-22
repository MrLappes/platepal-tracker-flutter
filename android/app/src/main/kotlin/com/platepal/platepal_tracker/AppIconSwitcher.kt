package com.platepal.platepaltracker

import android.app.Activity
import android.app.ActivityManager
import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Switches the launcher icon by enabling one of the launcher aliases in the manifest.
 *
 * Android may close the app when the alias it was started from is disabled, so a
 * choice is only applied once the app is in the background.
 */
class AppIconSwitcher(private val activity: Activity, messenger: BinaryMessenger) {
    private var pending: String? = null

    init {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "current" -> result.success(pending ?: active())
                "select" -> {
                    val id = call.arguments as? String
                    if (id in ALIASES) {
                        pending = id
                        result.success(null)
                    } else {
                        result.error("unknown_icon", "No launcher alias for $id", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    /** Call from onStop. */
    fun applyPending() {
        val id = pending ?: return
        // A picker, camera or share sheet on top of the app: wait for the real exit.
        if (activity.isChangingConfigurations || isCoveredByOtherActivity()) return
        pending = null
        if (id == active()) return
        try {
            enable(id)
        } catch (e: RuntimeException) {
            android.util.Log.w("AppIconSwitcher", "Could not switch the launcher icon", e)
        }
    }

    private fun active(): String =
        ALIASES.keys.firstOrNull {
            activity.packageManager.getComponentEnabledSetting(component(it)) ==
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        } ?: CLASSIC

    private fun enable(id: String) {
        // The new icon first: the app is never without a launcher entry.
        val states = ALIASES.keys.sortedByDescending { it == id }.associateWith {
            when {
                it == id && it != CLASSIC -> PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                it == CLASSIC && id != CLASSIC -> PackageManager.COMPONENT_ENABLED_STATE_DISABLED
                else -> PackageManager.COMPONENT_ENABLED_STATE_DEFAULT
            }
        }
        val manager = activity.packageManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            manager.setComponentEnabledSettings(
                states.map { (icon, state) ->
                    PackageManager.ComponentEnabledSetting(
                        component(icon), state, PackageManager.DONT_KILL_APP
                    )
                }
            )
        } else {
            states.forEach { (icon, state) ->
                manager.setComponentEnabledSetting(
                    component(icon), state, PackageManager.DONT_KILL_APP
                )
            }
        }
    }

    private fun isCoveredByOtherActivity(): Boolean {
        val manager = activity.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val top = manager.appTasks.firstOrNull()?.taskInfo?.topActivity ?: return false
        return top.className != activity.javaClass.name &&
            top.className != activity.componentName.className
    }

    private fun component(id: String) =
        ComponentName(activity.packageName, "com.platepal.platepaltracker.${ALIASES.getValue(id)}")

    private companion object {
        const val CHANNEL = "platepal_tracker/app_icon"
        const val CLASSIC = "classic"

        /** Icon id to activity-alias in AndroidManifest.xml; ids match app_icon_choice.dart. */
        val ALIASES = mapOf(
            CLASSIC to "MainActivity",
            "neon" to "IconNeon",
            "beast" to "IconBeast",
            "ninja" to "IconNinja",
            "lift" to "IconLift",
            "pixel" to "IconPixel",
        )
    }
}
