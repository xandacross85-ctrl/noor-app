package com.noorapp.noor

import android.content.Context
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.noorapp.noor/widget"
    private var pendingRoute: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingRoute = intent?.getStringExtra(MihrabWidgetProvider.EXTRA_ROUTE)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateWidget" -> {
                        val prefs = getSharedPreferences(
                            MihrabWidgetProvider.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        prefs.edit().apply {
                            putString("city", call.argument<String>("city") ?: "New Delhi")
                            putString("hijri_date", call.argument<String>("hijriDate") ?: "Hijri")
                            putString("next_prayer_name", call.argument<String>("nextPrayerName") ?: "Prayer")
                            putString("next_prayer_time", call.argument<String>("nextPrayerTime") ?: "--:--")
                            val epochMs = call.argument<Number>("nextPrayerEpochMs")?.toLong() ?: 0L
                            putLong("next_prayer_epoch_ms", epochMs)
                            apply()
                        }
                        MihrabWidgetProvider.updateAll(this)
                        result.success(true)
                    }
                    "getInitialRoute" -> {
                        val r = pendingRoute
                        pendingRoute = null
                        result.success(r)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        pendingRoute = intent.getStringExtra(MihrabWidgetProvider.EXTRA_ROUTE)
    }
}
