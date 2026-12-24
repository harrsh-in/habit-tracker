package com.harrsh.nudge

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Bundle
import android.widget.ArrayAdapter
import android.widget.ListView

// Asks for the theme of one widget. Android opens it from a long press on the widget, and before version 12 also for a new widget.
class NudgeWidgetConfigActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val widgetId =
            intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
        val result = Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
        // Going back keeps the theme.
        setResult(RESULT_CANCELED, result)
        // Another app can start this with any id. Android knows only the widgets of this app here.
        if (AppWidgetManager.getInstance(this).getAppWidgetInfo(widgetId) == null) return finish()

        val themes = WidgetTheme.entries
        val list = ListView(this)
        list.adapter =
            ArrayAdapter(this, android.R.layout.simple_list_item_single_choice, themes.map { getString(it.label) })
        list.choiceMode = ListView.CHOICE_MODE_SINGLE
        list.setItemChecked(WidgetTheme.of(this, widgetId).ordinal, true)
        list.setOnItemClickListener { _, _, index, _ ->
            themes[index].save(this, widgetId)
            // Android leaves the redraw to this screen.
            sendBroadcast(
                Intent(this, TodayWidgetReceiver::class.java)
                    .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                    .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, intArrayOf(widgetId)),
            )
            setResult(RESULT_OK, result)
            finish()
        }
        setContentView(list)
    }
}
