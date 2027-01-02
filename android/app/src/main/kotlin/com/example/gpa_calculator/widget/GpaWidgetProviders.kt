package com.example.gpa_calculator.widget

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Shared provider behavior: renders the widget from home_widget preferences
 * and handles the optional refresh action broadcast.
 */
abstract class BaseGpaWidgetProvider : HomeWidgetProvider() {
    protected abstract val widgetSize: WidgetSize
    protected open val supportsRefresh: Boolean = true

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        GpaWidgetRenderer.render(
            context = context,
            appWidgetManager = appWidgetManager,
            appWidgetIds = appWidgetIds,
            widgetData = widgetData,
            size = widgetSize,
        )
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == GpaWidgetRenderer.ACTION_REFRESH) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, javaClass))
            if (ids.isNotEmpty()) {
                GpaWidgetRenderer.render(
                    context = context,
                    appWidgetManager = manager,
                    appWidgetIds = ids,
                    widgetData = HomeWidgetPlugin.getData(context),
                    size = widgetSize,
                )
            }
        }
    }
}

class GpaSmallWidgetProvider : BaseGpaWidgetProvider() {
    override val widgetSize: WidgetSize = WidgetSize.SMALL
    override val supportsRefresh: Boolean = false
}

class GpaMediumWidgetProvider : BaseGpaWidgetProvider() {
    override val widgetSize: WidgetSize = WidgetSize.MEDIUM
}

class GpaLargeWidgetProvider : BaseGpaWidgetProvider() {
    override val widgetSize: WidgetSize = WidgetSize.LARGE
}
