package com.jufastore.jufa_store

import android.content.Context
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var pendingNativeRoute: String? = null
    private var updateChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        captureRouteFromIntent(intent)

        val prefs = getSharedPreferences(
            UpdateCheckBackgroundWorker.PREFS_NAME,
            Context.MODE_PRIVATE
        )
        if (prefs.getBoolean(UpdateCheckBackgroundWorker.KEY_UPDATE_NOTIF_ENABLED, true)) {
            UpdateCheckBackgroundWorker.schedule(applicationContext)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val route = intent.getStringExtra(UpdateCheckBackgroundWorker.EXTRA_NATIVE_ROUTE)
        if (!route.isNullOrEmpty()) {
            intent.removeExtra(UpdateCheckBackgroundWorker.EXTRA_NATIVE_ROUTE)
            val channel = updateChannel
            if (channel != null) {
                channel.invokeMethod("onNativeRoute", route)
            } else {
                pendingNativeRoute = route
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME
        )
        updateChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleBackgroundCheck" -> {
                    UpdateCheckBackgroundWorker.schedule(applicationContext)
                    result.success(true)
                }
                "cancelBackgroundCheck" -> {
                    UpdateCheckBackgroundWorker.cancel(applicationContext)
                    result.success(true)
                }
                "consumeInitialRoute" -> {
                    val route = pendingNativeRoute
                    pendingNativeRoute = null
                    result.success(route)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun captureRouteFromIntent(intent: Intent?) {
        val route = intent?.getStringExtra(UpdateCheckBackgroundWorker.EXTRA_NATIVE_ROUTE)
        if (!route.isNullOrEmpty()) {
            pendingNativeRoute = route
            intent.removeExtra(UpdateCheckBackgroundWorker.EXTRA_NATIVE_ROUTE)
        }
    }

    companion object {
        private const val CHANNEL_NAME = "com.jufastore.app/native_update"
    }
}
