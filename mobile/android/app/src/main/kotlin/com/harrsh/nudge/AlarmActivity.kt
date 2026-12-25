package com.harrsh.nudge

import android.app.NotificationManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// The screen of a ringing alarm. It has its own task and runs only `alarmMain` of lib/main.dart, so closing it leads back to the lock screen or to what was open, never into the app. The copy of flutter_local_notifications in third_party/ opens it, once per alarm, so two alarms lie on top of each other.
class AlarmActivity : FlutterActivity() {
    private val close = Runnable { finish() }

    override fun getDartEntrypointFunctionName() = "alarmMain"

    override fun getDartEntrypointArgs() = listOfNotNull(intent.getStringExtra("payload"))

    // The other side is lib/core/notifications/phone.dart. It presses the button of the notification, so the answer is saved in the background and this screen can close at once.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nudge/alarm")
            .setMethodCallHandler { call, result ->
                findAlarm()?.notification?.actions?.find { it.title.toString() == call.arguments }?.actionIntent?.send()
                result.success(null)
                finish()
            }
    }

    // An alarm that was answered in its notification or rang to its end needs no screen.
    override fun onResume() {
        super.onResume()
        val alarm = findAlarm()
        if (alarm == null) {
            finish()
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val end = alarm.postTime + alarm.notification.timeoutAfter
            window.decorView.postDelayed(close, end - System.currentTimeMillis())
        }
    }

    override fun onPause() {
        window.decorView.removeCallbacks(close)
        super.onPause()
    }

    private fun findAlarm() =
        getSystemService(NotificationManager::class.java)
            .activeNotifications
            .find { it.id == intent.getIntExtra("notificationId", 0) }
}
