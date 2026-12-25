package com.zibaentertainment.simple_plate

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import java.time.LocalDate

/** Today's calories against the goal. The numbers come from lib/services/widget_service.dart. */
class CalorieWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    private fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        val data = HomeWidgetPlugin.getData(context)
        val day = data.getString("day", null)
        // Nothing from the app yet: just installed, or updated from 2.3.0, which kept its numbers
        // in another way. A 0 would say that nothing was logged.
        val unknown = day == null
        // The numbers of another day: nothing is logged yet today.
        val today = day == LocalDate.now().toString()
        val net = if (today) data.getInt("net", 0) else 0
        val burned = if (today) data.getInt("burned", 0) else 0
        val goal = data.getInt("goal_calories", 2000)
        val over = net > goal

        val views = RemoteViews(context.packageName, R.layout.home_widget_layout)
        views.setTextViewText(R.id.widget_calories, if (unknown) "–" else net.toString())
        views.setTextViewText(
            R.id.widget_calories_label,
            context.getString(if (burned > 0) R.string.widget_net else R.string.widget_eaten)
        )
        views.setProgressBar(R.id.widget_progress, goal.coerceAtLeast(1), net.coerceAtMost(goal), false)
        views.setTextViewText(R.id.widget_remaining, context.getString(R.string.widget_left, goal - net))
        views.setTextViewText(R.id.widget_over, context.getString(R.string.widget_over, net - goal))
        // Two views each, so the red follows light and dark like the rest of the layout
        views.setViewVisibility(R.id.widget_progress, if (over) View.GONE else View.VISIBLE)
        views.setViewVisibility(R.id.widget_progress_over, if (over) View.VISIBLE else View.GONE)
        views.setViewVisibility(
            R.id.widget_remaining,
            when {
                over -> View.GONE
                unknown -> View.INVISIBLE
                else -> View.VISIBLE
            }
        )
        views.setViewVisibility(R.id.widget_over, if (over) View.VISIBLE else View.GONE)

        // Tap the widget to open the app, the plus to log food
        val launchIntent = context.packageManager
            .getLaunchIntentForPackage(context.packageName)
        val pendingIntent = PendingIntent.getActivity(
            context,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
        views.setOnClickPendingIntent(
            R.id.widget_log,
            HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("platesimple://log")
            )
        )

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}
