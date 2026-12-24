package com.harrsh.nudge

import android.Manifest
import android.app.KeyguardManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // True while the app shows an alarm that is not answered yet.
    private var isAlarmOpen = false
    private val internetStatus by lazy { InternetStatus(this) }

    override fun onCreate(savedInstanceState: Bundle?) {
        readIntent(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        readIntent(intent)
        super.onNewIntent(intent)
    }

    // Only an alarm may show over the lock screen, never the list of habits.
    override fun onResume() {
        super.onResume()
        showOverLockScreen(isAlarmOpen)
    }

    // Android reads this before it starts the activity again, so it is on while the app is in the background, for the next alarm to open. Not when the phone gets locked with the app in front: the app would stay visible.
    override fun onStop() {
        super.onStop()
        val isLocked = getSystemService(KeyguardManager::class.java).isKeyguardLocked
        val isScreenOn = getSystemService(PowerManager::class.java).isInteractive
        if (isScreenOn && !isLocked) showOverLockScreen(true)
    }

    // The other side is lib/core/notifications/phone.dart.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "nudge/internet").setStreamHandler(internetStatus)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nudge/phone")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openChannelSettings" -> {
                        openChannelSettings(call.arguments as String)
                        result.success(null)
                    }
                    "canAskAgain" ->
                        result.success(
                            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                                shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS),
                        )
                    "closeAlarm" -> {
                        isAlarmOpen = false
                        showOverLockScreen(false)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    // Flutter does not cancel the stream when the app closes.
    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        internetStatus.onCancel(null)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    // Android has a page per channel since version 8. Before that there is one page for the whole app.
    private fun openChannelSettings(channelId: String) {
        val settings =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    .putExtra(Settings.EXTRA_CHANNEL_ID, channelId)
            } else {
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                    .setData(Uri.fromParts("package", packageName, null))
            }
        startActivity(settings)
    }

    // The payload is the JSON of lib/core/notifications/app_notification.dart. An intent from the recent apps list is an old one.
    private fun readIntent(intent: Intent) {
        isAlarmOpen =
            intent.action == "SELECT_NOTIFICATION" &&
            intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY == 0 &&
            intent.getStringExtra("payload")?.contains("\"channel\":\"alarm\"") == true
        showOverLockScreen(isAlarmOpen)
    }

    private fun showOverLockScreen(show: Boolean) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O_MR1) return
        setShowWhenLocked(show)
        setTurnScreenOn(show)
    }
}
