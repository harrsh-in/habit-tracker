package com.harrsh.nudge

import android.appwidget.AppWidgetManager
import android.content.Context
import android.net.Uri
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver

class TodayWidgetReceiver : HomeWidgetGlanceWidgetReceiver<TodayWidget>() {
    override val glanceAppWidget = TodayWidget()

    // Android calls this for a new widget, after a restart, and at midnight (sync_home_widget.dart). With no list for today, Dart is asked for one.
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        super.onUpdate(context, appWidgetManager, appWidgetIds)
        if (todayList(context) == null) {
            HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("nudge://refresh")).send()
        }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        WidgetTheme.forget(context, appWidgetIds)
    }
}
