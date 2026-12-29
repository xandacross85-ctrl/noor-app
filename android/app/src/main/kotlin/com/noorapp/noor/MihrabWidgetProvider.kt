package com.noorapp.noor

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class MihrabWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateSingleWidget(context, appWidgetManager, appWidgetId)
        }
        schedulePeriodicRefresh(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarmManager.cancel(refreshPendingIntent(context))
    }

    companion object {
        const val PREFS_NAME = "mihrab_widget_prefs"
        const val EXTRA_ROUTE = "target_route"

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, MihrabWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            if (ids.isEmpty()) return
            for (id in ids) {
                updateSingleWidget(context, manager, id)
            }
            schedulePeriodicRefresh(context)
        }

        private fun updateSingleWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val city = prefs.getString("city", "New Delhi") ?: "New Delhi"
            val hijri = prefs.getString("hijri_date", "Hijri") ?: "Hijri"
            val nextName = prefs.getString("next_prayer_name", "Prayer") ?: "Prayer"
            val nextTime = prefs.getString("next_prayer_time", "--:--") ?: "--:--"
            val targetMs = prefs.getLong("next_prayer_epoch_ms", 0L)

            val countdownText = formatCountdown(targetMs)

            val views = RemoteViews(context.packageName, R.layout.mihrab_widget).apply {
                setTextViewText(R.id.widget_city, "• $city")
                setTextViewText(R.id.widget_hijri, hijri)
                setTextViewText(R.id.widget_prayer_name, nextName)
                setTextViewText(R.id.widget_prayer_time, nextTime)
                setTextViewText(R.id.widget_countdown, countdownText)

                setOnClickPendingIntent(
                    R.id.mihrab_widget_root,
                    routePendingIntent(context, 100, "home")
                )
                setOnClickPendingIntent(
                    R.id.widget_btn_qibla,
                    routePendingIntent(context, 101, "qibla")
                )
                setOnClickPendingIntent(
                    R.id.widget_btn_quran,
                    routePendingIntent(context, 102, "quran")
                )
                setOnClickPendingIntent(
                    R.id.widget_btn_tasbih,
                    routePendingIntent(context, 103, "tasbih")
                )
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        private fun formatCountdown(targetMs: Long): String {
            if (targetMs <= 0L) return "Next prayer synced offline"
            val diffMs = targetMs - System.currentTimeMillis()
            if (diffMs <= 0L) return "Prayer time now"
            val totalMinutes = (diffMs / 60_000L).toInt()
            val hours = totalMinutes / 60
            val minutes = totalMinutes % 60
            return when {
                hours > 0 && minutes > 0 -> "in ${hours}h ${minutes}m"
                hours > 0 -> "in ${hours}h"
                minutes > 0 -> "in $minutes min"
                else -> "in <1 min"
            }
        }

        private fun routePendingIntent(
            context: Context,
            requestCode: Int,
            route: String
        ): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(EXTRA_ROUTE, route)
            }
            return PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        private fun refreshPendingIntent(context: Context): PendingIntent {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, MihrabWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            val intent = Intent(context, MihrabWidgetProvider::class.java).apply {
                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            }
            return PendingIntent.getBroadcast(
                context,
                200,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        private fun schedulePeriodicRefresh(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intervalMs = 5 * 60 * 1000L // every 5 minutes
            alarmManager.setInexactRepeating(
                AlarmManager.RTC,
                System.currentTimeMillis() + intervalMs,
                intervalMs,
                refreshPendingIntent(context)
            )
        }
    }
}
