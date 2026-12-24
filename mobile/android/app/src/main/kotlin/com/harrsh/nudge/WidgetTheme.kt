package com.harrsh.nudge

import android.content.Context
import androidx.annotation.StringRes
import androidx.core.content.edit
import es.antonborri.home_widget.HomeWidgetPlugin

// The theme of one widget, saved under the id that Android gave the widget. SYSTEM follows the phone.
enum class WidgetTheme(@StringRes val label: Int) {
    SYSTEM(R.string.theme_system),
    LIGHT(R.string.theme_light),
    DARK(R.string.theme_dark),
    ;

    fun save(context: Context, widgetId: Int) = HomeWidgetPlugin.getData(context).edit { putString(key(widgetId), name) }

    companion object {
        private fun key(widgetId: Int) = "widget_theme_$widgetId"

        fun of(context: Context, widgetId: Int): WidgetTheme {
            val saved = HomeWidgetPlugin.getData(context).getString(key(widgetId), null)
            return entries.find { it.name == saved } ?: SYSTEM
        }

        fun forget(context: Context, widgetIds: IntArray) =
            HomeWidgetPlugin.getData(context).edit { widgetIds.forEach { remove(key(it)) } }
    }
}
