package com.harrsh.nudge

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

// Tells whether the internet works, by Android's own check, so a Wi-Fi with no internet behind it counts as offline. The other side is lib/core/internet.dart.
class InternetStatus(context: Context) : EventChannel.StreamHandler {
    private val connectivity = context.getSystemService(ConnectivityManager::class.java)
    private val mainThread = Handler(Looper.getMainLooper())
    private var callback: ConnectivityManager.NetworkCallback? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        // Android calls back on its own thread, and Flutter takes events only on the main one.
        fun send(capabilities: NetworkCapabilities?) {
            val isOnline = capabilities?.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) == true
            mainThread.post { events.success(isOnline) }
        }
        // With no network at all, Android does not call back until there is one.
        send(connectivity.getNetworkCapabilities(connectivity.activeNetwork))
        callback =
            object : ConnectivityManager.NetworkCallback() {
                override fun onCapabilitiesChanged(network: Network, capabilities: NetworkCapabilities) = send(capabilities)

                override fun onLost(network: Network) = send(null)
            }.also(connectivity::registerDefaultNetworkCallback)
    }

    override fun onCancel(arguments: Any?) {
        callback?.let(connectivity::unregisterNetworkCallback)
        callback = null
    }
}
