package com.harrsh.nudge

import android.content.Context
import android.net.Uri
import android.text.format.DateFormat
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.content.edit
import androidx.glance.ColorFilter
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.action.ActionParameters
import androidx.glance.action.actionParametersOf
import androidx.glance.action.actionStartActivity
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.components.Scaffold
import androidx.glance.appwidget.lazy.LazyColumn
import androidx.glance.appwidget.lazy.items
import androidx.glance.appwidget.provideContent
import androidx.glance.color.ColorProvider
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.actionStartActivity
import java.time.LocalDate
import java.time.LocalTime
import java.time.format.DateTimeFormatter
import org.json.JSONArray
import org.json.JSONObject

// The list of lib/core/home_widget/home_widget_data.dart, saved under this key.
private const val KEY = "today"

private val LocalTheme = staticCompositionLocalOf { WidgetTheme.SYSTEM }

private class Shade(private val day: Color, private val night: Color) {
    @Composable
    fun color(): ColorProvider =
        when (LocalTheme.current) {
            WidgetTheme.SYSTEM -> ColorProvider(day, night)
            WidgetTheme.LIGHT -> ColorProvider(day)
            WidgetTheme.DARK -> ColorProvider(night)
        }
}

// The shades of lib/core/app_colors.dart.
private val background = Shade(Color(0xFFFFFFFF), Color(0xFF262D40))
private val cell = Shade(Color(0xFFE4E7EE), Color(0xFF38415A))
private val text = Shade(Color(0xFF1E222B), Color(0xFFF2F4FA))
private val muted = Shade(Color(0xFF555E6E), Color(0xFFC6CEE1))

private class StatusLook(val icon: Int, val label: String, day: Color, night: Color, isSoft: Boolean = true) {
    val shade = Shade(day, night)
    val fill = if (isSoft) Shade(day.copy(alpha = 0.12f), night.copy(alpha = 0.18f)) else cell
}

private val looks =
    mapOf(
        "done" to StatusLook(R.drawable.ic_notification, "Done", Color(0xFF116F35), Color(0xFF4ADE80)),
        "failed" to StatusLook(R.drawable.ic_widget_failed, "Failed", Color(0xFFB91C1C), Color(0xFFFF6270)),
        "skipped" to StatusLook(R.drawable.ic_widget_skipped, "Skipped", Color(0xFF0F6A73), Color(0xFF5CD0DC)),
        "pending" to
            StatusLook(R.drawable.ic_widget_pending, "Not done", Color(0xFF555E6E), Color(0xFFC6CEE1), isSoft = false),
    )

// The saved list, or null when there is none for today.
fun todayList(context: Context): JSONObject? =
    HomeWidgetPlugin.getData(context)
        .getString(KEY, null)
        ?.let(::JSONObject)
        ?.takeIf { it.getString("date") == LocalDate.now().toString() }

// The list of Today on the home screen. A tap on a disc marks the item, a tap on a numeric item asks for its number in the app, a tap anywhere else opens the app.
class TodayWidget : GlanceAppWidget() {
    override val stateDefinition = HomeWidgetGlanceStateDefinition()

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val widgetId = GlanceAppWidgetManager(context).getAppWidgetId(id)
        provideContent {
            // Read here, so a change of the saved list or theme draws the widget again.
            currentState<HomeWidgetGlanceState>()
            CompositionLocalProvider(LocalTheme provides WidgetTheme.of(context, widgetId)) {
                TodayContent(todayList(LocalContext.current))
            }
        }
    }
}

@Composable
private fun TodayContent(list: JSONObject?) {
    val items = list?.getJSONArray("items") ?: JSONArray()
    Scaffold(
        backgroundColor = background.color(),
        horizontalPadding = 0.dp,
        modifier = GlanceModifier.clickable(actionStartActivity<MainActivity>()),
        titleBar = {
            Row(
                modifier = GlanceModifier.fillMaxWidth().padding(start = 16.dp, top = 12.dp, end = 16.dp, bottom = 4.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text("Today", GlanceModifier.defaultWeight(), style(18, text))
                list?.optString("progress")?.takeIf { !list.isNull("progress") }?.let { Text(it, style = style(13, muted)) }
            }
        },
    ) {
        if (items.length() == 0) {
            Box(GlanceModifier.fillMaxSize(), Alignment.Center) {
                Text(
                    if (list == null) LocalContext.current.getString(R.string.widget_no_list) else "Nothing on this day.",
                    style = style(15, muted),
                )
            }
        } else {
            LazyColumn(GlanceModifier.fillMaxSize()) {
                items(List(items.length(), items::getJSONObject), { it.getString("id").hashCode().toLong() }) { ItemRow(it) }
            }
        }
    }
}

@Composable
private fun ItemRow(item: JSONObject) {
    val status = item.getString("status")
    val look = looks.getValue(status)
    val details = listOfNotNull(timeLabel(item), item.getString("detail").ifEmpty { null })
    // Only the app can ask for a number (open_from_home_widget.dart).
    val askAmount =
        if (item.getBoolean("isNumeric")) {
            actionStartActivity<MainActivity>(LocalContext.current, Uri.parse("nudge://log?id=${item.getString("id")}"))
        } else {
            null
        }
    Row(GlanceModifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        Column(GlanceModifier.defaultWeight().padding(start = 16.dp, top = 8.dp, bottom = 8.dp).clickable(askAmount ?: actionStartActivity<MainActivity>())) {
            Text(item.getString("title"), maxLines = 1, style = style(15, text))
            if (details.isNotEmpty()) Text(details.joinToString(" | "), maxLines = 1, style = style(12, muted))
        }
        Box(
            GlanceModifier.size(56.dp, 48.dp)
                .clickable(
                    askAmount
                        ?: actionRunCallback<MarkAction>(
                            actionParametersOf(
                                MarkAction.item to item.getString("id"),
                                MarkAction.status to if (status == "done") "pending" else "done",
                            ),
                        ),
                ),
            Alignment.Center,
        ) {
            Image(ImageProvider(R.drawable.widget_disc), null, GlanceModifier.size(32.dp), colorFilter = ColorFilter.tint(look.fill.color()))
            Image(ImageProvider(look.icon), look.label, GlanceModifier.size(18.dp), colorFilter = ColorFilter.tint(look.shade.color()))
        }
    }
}

@Composable
private fun style(size: Int, shade: Shade) = TextStyle(shade.color(), size.sp)

@Composable
private fun timeLabel(item: JSONObject): String? {
    if (item.isNull("time")) return null
    val pattern = if (DateFormat.is24HourFormat(LocalContext.current)) "HH:mm" else "h:mm a"
    return LocalTime.parse(item.getString("time")).format(DateTimeFormatter.ofPattern(pattern))
}

// Shows the new status at once, as Dart needs a moment to start. Then Dart saves it (answer_home_widget.dart) and writes the true list.
class MarkAction : ActionCallback {
    override suspend fun onAction(context: Context, glanceId: GlanceId, parameters: ActionParameters) {
        val list = todayList(context) ?: return
        val items = list.getJSONArray("items")
        val item = List(items.length(), items::getJSONObject).first { it.getString("id") == parameters[MarkAction.item] }
        item.put("status", parameters[status])
        HomeWidgetPlugin.getData(context).edit(commit = true) { putString(KEY, list.toString()) }
        TodayWidget().update(context, glanceId)
        val uri =
            Uri.Builder()
                .scheme("nudge")
                .authority("mark")
                .appendQueryParameter("item", parameters[MarkAction.item])
                .appendQueryParameter("day", item.getString("day"))
                .appendQueryParameter("status", parameters[status])
                .build()
        HomeWidgetBackgroundIntent.getBroadcast(context, uri).send()
    }

    companion object {
        val item = ActionParameters.Key<String>("item")
        val status = ActionParameters.Key<String>("status")
    }
}
