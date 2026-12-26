package com.harrsh.nudge

import android.Manifest
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val internetStatus by lazy { InternetStatus(this) }

    // The other side is lib/core/notifications/phone.dart.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "nudge/internet").setStreamHandler(internetStatus)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nudge/integrity")
            .setMethodCallHandler(PlayIntegrity(this))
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
}
