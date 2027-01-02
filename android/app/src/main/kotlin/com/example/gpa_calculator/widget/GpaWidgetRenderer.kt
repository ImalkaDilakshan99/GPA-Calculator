package com.example.gpa_calculator.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Shader
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import com.example.gpa_calculator.MainActivity
import com.example.gpa_calculator.R
import org.json.JSONArray
import kotlin.math.max
import kotlin.math.min

/** A parsed semester GPA entry from the widget shared preferences. */
private data class SemesterEntry(
    val name: String,
    val gpa: Double,
)

/**
 * Renders the small, medium, and large GPA home screen widgets using
 * [RemoteViews]. All values come from the shared preferences written by the
 * Flutter `GpaWidgetService`.
 */
object GpaWidgetRenderer {
    const val ACTION_REFRESH = "com.example.gpa_calculator.action.REFRESH_GPA_WIDGET"

    private const val KEY_CGPA = "cgpa"
    private const val KEY_LATEST_GPA = "latest_semester_gpa"
    private const val KEY_LATEST_NAME = "latest_semester_name"
    private const val KEY_COMPLETED_COUNT = "completed_semester_count"
    private const val KEY_HISTORY = "semester_history"
    private const val KEY_MESSAGE = "motivational_message"
    private const val KEY_ACCENT = "accent_color"
    private const val KEY_ACCENT_LIGHT = "accent_light_color"
    private const val KEY_ACCENT_DARK = "accent_dark_color"
    private const val KEY_APPEARANCE = "appearance_mode"
    private const val KEY_HAS_SEMESTERS = "has_semesters"
    private const val KEY_HAS_RECORDS = "has_records"
    private const val KEY_HAS_COMPLETED = "has_completed_semester"
    private const val KEY_MAX_GPA = "max_gpa"
    private const val KEY_MIN_GPA = "min_gpa"
    private const val KEY_IS_HIGHER_BETTER = "is_higher_better"
    private const val KEY_DECIMALS = "decimal_places"

    private const val MAX_HISTORY_BARS = 6
    private const val MAX_HISTORY_ROWS = 3

    fun render(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
        size: WidgetSize,
    ) {
        for (appWidgetId in appWidgetIds) {
            try {
                val views = buildViews(context, widgetData, size)
                appWidgetManager.updateAppWidget(appWidgetId, views)
            } catch (_: Exception) {
                // Never crash the launcher; keep the previous widget content.
            }
        }
    }

    private fun buildViews(
        context: Context,
        prefs: SharedPreferences,
        size: WidgetSize,
    ): RemoteViews {
        val appearance = prefs.getString(KEY_APPEARANCE, "dark") ?: "dark"
        val palette = WidgetPalette.resolve(context, appearance)
        val accentHex = prefs.getString(KEY_ACCENT, null)
        val accent = WidgetPalette.parseColor(
            if (palette.isDark) {
                prefs.getString(KEY_ACCENT_DARK, null) ?: accentHex
            } else {
                prefs.getString(KEY_ACCENT_LIGHT, null) ?: accentHex
            },
            palette.fallbackAccent,
        )

        val hasSemesters = prefs.getBoolean(KEY_HAS_SEMESTERS, false)
        val hasRecords = prefs.getBoolean(KEY_HAS_RECORDS, false)
        val hasCompleted = prefs.getBoolean(KEY_HAS_COMPLETED, false)
        val cgpa = prefs.getString(KEY_CGPA, "--") ?: "--"
        val latestGpa = prefs.getString(KEY_LATEST_GPA, "--") ?: "--"
        val latestName = prefs.getString(KEY_LATEST_NAME, "") ?: ""
        val completedCount = prefs.getInt(KEY_COMPLETED_COUNT, 0)
        val message = prefs.getString(KEY_MESSAGE, null)
            ?: context.getString(R.string.widget_default_message)
        val maxGpa = prefs.getString(KEY_MAX_GPA, "4.0")?.toDoubleOrNull() ?: 4.0
        val minGpa = prefs.getString(KEY_MIN_GPA, "0.0")?.toDoubleOrNull() ?: 0.0
        val isHigherBetter = prefs.getBoolean(KEY_IS_HIGHER_BETTER, true)
        val decimals = prefs.getInt(KEY_DECIMALS, 2).coerceIn(0, 4)
        val history = parseHistory(prefs.getString(KEY_HISTORY, "[]"))

        val layoutRes = when (size) {
            WidgetSize.SMALL -> R.layout.widget_gpa_small
            WidgetSize.MEDIUM -> R.layout.widget_gpa_medium
            WidgetSize.LARGE -> R.layout.widget_gpa_large
        }
        val views = RemoteViews(context.packageName, layoutRes)

        // ── Theme & accent ───────────────────────────────────────────────
        views.setInt(R.id.widget_root, "setBackgroundResource", palette.backgroundRes)
        tintIcon(views, R.id.widget_icon, accent)
        if (size != WidgetSize.SMALL) {
            views.setTextColor(R.id.widget_title, palette.textPrimary)
        }
        views.setTextColor(R.id.widget_cgpa_label, palette.textSecondary)
        views.setTextColor(R.id.widget_cgpa, accent)

        // ── Common data ──────────────────────────────────────────────────
        val displayCgpa = if (hasCompleted) cgpa else "--"
        val displayLatest = if (hasCompleted) latestGpa else "--"
        views.setTextViewText(R.id.widget_cgpa, displayCgpa)

        if (size != WidgetSize.SMALL) {
            views.setTextColor(R.id.widget_latest, palette.textSecondary)
            views.setTextViewText(R.id.widget_latest, displayLatest)
        }

        when (size) {
            WidgetSize.SMALL -> {
                // Small widget focuses purely on the full-size CGPA value.
            }

            WidgetSize.MEDIUM -> {
                configureMedium(
                    context = context,
                    views = views,
                    palette = palette,
                    accent = accent,
                    hasCompleted = hasCompleted,
                    cgpa = cgpa,
                    completedCount = completedCount,
                    message = message,
                    maxGpa = maxGpa,
                    minGpa = minGpa,
                    isHigherBetter = isHigherBetter,
                )
            }

            WidgetSize.LARGE -> {
                configureLarge(
                    context = context,
                    views = views,
                    palette = palette,
                    accent = accent,
                    hasCompleted = hasCompleted,
                    hasSemesters = hasSemesters,
                    hasRecords = hasRecords,
                    cgpa = cgpa,
                    completedCount = completedCount,
                    message = message,
                    history = history,
                    maxGpa = maxGpa,
                    minGpa = minGpa,
                    isHigherBetter = isHigherBetter,
                    decimals = decimals,
                )
            }
        }

        // ── Click actions ────────────────────────────────────────────────
        val launchIntent = Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_MAIN
            addCategory(Intent.CATEGORY_LAUNCHER)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val launchPendingIntent = PendingIntent.getActivity(
            context,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        views.setOnClickPendingIntent(R.id.widget_root, launchPendingIntent)

        if (size != WidgetSize.SMALL) {
            tintIcon(views, R.id.widget_refresh, palette.textSecondary)
            val refreshIntent = Intent(context, refreshTarget(size)).apply {
                action = ACTION_REFRESH
                data = Uri.parse("gpa-widget://refresh/${size.name.lowercase()}")
            }
            val refreshPendingIntent = PendingIntent.getBroadcast(
                context,
                refreshRequestCode(size),
                refreshIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_refresh, refreshPendingIntent)
        }

        return views
    }

    private fun configureMedium(
        context: Context,
        views: RemoteViews,
        palette: WidgetPalette,
        accent: Int,
        hasCompleted: Boolean,
        cgpa: String,
        completedCount: Int,
        message: String,
        maxGpa: Double,
        minGpa: Double,
        isHigherBetter: Boolean,
    ) {
        views.setTextColor(R.id.widget_latest_label, palette.textSecondary)
        views.setTextColor(R.id.widget_semester_label, palette.textSecondary)
        views.setTextColor(R.id.widget_latest, palette.textPrimary)
        views.setTextColor(R.id.widget_semester_count, palette.textPrimary)
        views.setTextColor(R.id.widget_message, palette.textSecondary)
        views.setTextViewText(R.id.widget_latest_label, "Latest Semester GPA")
        views.setTextViewText(R.id.widget_semester_label, "Completed Semesters")
        views.setTextViewText(R.id.widget_semester_count, if (hasCompleted) completedCount.toString() else "0")
        views.setTextViewText(R.id.widget_message, message)

        if (hasCompleted) {
            val score = normalizedScore(
                cgpa.toDoubleOrNull() ?: 0.0,
                maxGpa,
                minGpa,
                isHigherBetter,
            )
            val bitmap = buildProgressBitmap(
                progress = score,
                accent = accent,
                track = palette.track,
            )
            views.setImageViewBitmap(R.id.widget_progress_image, bitmap)
            views.setViewVisibility(R.id.widget_progress_image, View.VISIBLE)
        } else {
            views.setViewVisibility(R.id.widget_progress_image, View.GONE)
        }
    }

    private fun configureLarge(
        context: Context,
        views: RemoteViews,
        palette: WidgetPalette,
        accent: Int,
        hasCompleted: Boolean,
        hasSemesters: Boolean,
        hasRecords: Boolean,
        cgpa: String,
        completedCount: Int,
        message: String,
        history: List<SemesterEntry>,
        maxGpa: Double,
        minGpa: Double,
        isHigherBetter: Boolean,
        decimals: Int,
    ) {
        views.setTextColor(R.id.widget_latest_label, palette.textSecondary)
        views.setTextColor(R.id.widget_semester_label, palette.textSecondary)
        views.setTextColor(R.id.widget_latest, palette.textPrimary)
        views.setTextColor(R.id.widget_semester_count, palette.textPrimary)
        views.setTextColor(R.id.widget_message, palette.textSecondary)
        views.setTextColor(R.id.widget_history_label, palette.textSecondary)
        views.setTextViewText(R.id.widget_latest_label, "Latest Semester GPA")
        views.setTextViewText(R.id.widget_semester_label, "Completed Semesters")
        views.setTextViewText(R.id.widget_semester_count, if (hasCompleted) completedCount.toString() else "0")
        views.setTextViewText(R.id.widget_message, message)

        views.removeAllViews(R.id.widget_history_container)

        if (!hasCompleted || history.isEmpty()) {
            views.setViewVisibility(R.id.widget_chart_image, View.GONE)
            views.setViewVisibility(R.id.widget_history_label, View.VISIBLE)
            val emptyRow = RemoteViews(context.packageName, R.layout.widget_history_row)
            emptyRow.setTextViewText(
                R.id.history_name,
                when {
                    hasRecords -> "No completed semesters yet"
                    hasSemesters -> "Add subjects to your semester to get started"
                    else -> "Add your first semester to get started"
                },
            )
            emptyRow.setTextViewText(R.id.history_gpa, "")
            emptyRow.setTextColor(R.id.history_name, palette.textSecondary)
            views.addView(R.id.widget_history_container, emptyRow)
            return
        }

        views.setViewVisibility(R.id.widget_chart_image, View.VISIBLE)
        views.setImageViewBitmap(
            R.id.widget_chart_image,
            buildHistoryChartBitmap(
                history = history,
                accent = accent,
                palette = palette,
                maxGpa = maxGpa,
                minGpa = minGpa,
                isHigherBetter = isHigherBetter,
            ),
        )

        val shown = history.takeLast(MAX_HISTORY_ROWS).reversed()
        for (entry in shown) {
            val row = RemoteViews(context.packageName, R.layout.widget_history_row)
            row.setTextViewText(R.id.history_name, entry.name)
            row.setTextViewText(
                R.id.history_gpa,
                String.format(java.util.Locale.US, "%.${decimals}f", entry.gpa),
            )
            row.setTextColor(R.id.history_name, palette.textSecondary)
            row.setTextColor(R.id.history_gpa, accent)
            views.addView(R.id.widget_history_container, row)
        }
    }

    private fun tintIcon(views: RemoteViews, viewId: Int, color: Int) {
        views.setInt(viewId, "setColorFilter", color)
    }

    private fun normalizedScore(
        value: Double,
        maxGpa: Double,
        minGpa: Double,
        isHigherBetter: Boolean,
    ): Double {
        val range = maxGpa - minGpa
        if (range == 0.0) return 0.0
        val raw = if (isHigherBetter) {
            (value - minGpa) / range
        } else {
            (maxGpa - value) / range
        }
        return raw.coerceIn(0.0, 1.0)
    }

    private fun parseHistory(json: String?): List<SemesterEntry> {
        if (json.isNullOrBlank()) return emptyList()
        return try {
            val array = JSONArray(json)
            val entries = mutableListOf<SemesterEntry>()
            for (i in 0 until array.length()) {
                val obj = array.optJSONObject(i) ?: continue
                val name = obj.optString("name", "")
                val gpa = obj.optDouble("gpa", Double.NaN)
                if (!gpa.isNaN()) {
                    entries.add(SemesterEntry(name.ifBlank { "Semester" }, gpa))
                }
            }
            entries
        } catch (_: Exception) {
            emptyList()
        }
    }

    /** Draws a rounded progress track with an accent fill into a small bitmap. */
    private fun buildProgressBitmap(
        progress: Double,
        accent: Int,
        track: Int,
    ): Bitmap {
        val width = 500
        val height = 28
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val radius = height / 2f

        val trackPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = track }
        canvas.drawRoundRect(RectF(0f, 0f, width.toFloat(), height.toFloat()), radius, radius, trackPaint)

        val fillWidth = max(radius * 2f, width * progress.toFloat()).coerceAtMost(width.toFloat())
        val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = accent }
        canvas.drawRoundRect(RectF(0f, 0f, fillWidth, height.toFloat()), radius, radius, fillPaint)

        return bitmap
    }

    /** Draws a clean line chart with gradient fill of semester GPA performance. */
    private fun buildHistoryChartBitmap(
        history: List<SemesterEntry>,
        accent: Int,
        palette: WidgetPalette,
        maxGpa: Double,
        minGpa: Double,
        isHigherBetter: Boolean,
    ): Bitmap {
        val width = 720
        val height = 260
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val entries = history.takeLast(MAX_HISTORY_BARS)
        if (entries.isEmpty()) return bitmap

        val horizontalPadding = 28f
        val topPadding = 24f
        val baselineY = height - 18f
        val usableHeight = baselineY - topPadding
        val usableWidth = width - (horizontalPadding * 2f)

        // Subtle horizontal guide lines
        val gridPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.track
            strokeWidth = 2f
        }
        canvas.drawLine(horizontalPadding, topPadding, width - horizontalPadding, topPadding, gridPaint)
        val midY = topPadding + usableHeight / 2f
        canvas.drawLine(horizontalPadding, midY, width - horizontalPadding, midY, gridPaint)

        // Subtle baseline
        val baselinePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.border
            strokeWidth = 2f
        }
        canvas.drawLine(horizontalPadding, baselineY, width - horizontalPadding, baselineY, baselinePaint)

        // Compute plotted point coordinates
        val points = entries.mapIndexed { index, entry ->
            val x = if (entries.size == 1) {
                width / 2f
            } else {
                horizontalPadding + (usableWidth * index / (entries.size - 1))
            }
            val score = normalizedScore(entry.gpa, maxGpa, minGpa, isHigherBetter)
            val y = baselineY - (usableHeight * score.toFloat())
            x to y
        }

        if (points.size >= 2) {
            // Area fill path under the line
            val fillPath = Path().apply {
                moveTo(points.first().first, baselineY)
                for ((x, y) in points) {
                    lineTo(x, y)
                }
                lineTo(points.last().first, baselineY)
                close()
            }
            val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.FILL
                shader = LinearGradient(
                    0f,
                    topPadding,
                    0f,
                    baselineY,
                    withAlpha(accent, 0.30f),
                    withAlpha(accent, 0.0f),
                    Shader.TileMode.CLAMP,
                )
            }
            canvas.drawPath(fillPath, fillPaint)

            // Crisp connected line stroke
            val linePath = Path().apply {
                moveTo(points.first().first, points.first().second)
                for (i in 1 until points.size) {
                    lineTo(points[i].first, points[i].second)
                }
            }
            val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = accent
                style = Paint.Style.STROKE
                strokeWidth = 6f
                strokeCap = Paint.Cap.ROUND
                strokeJoin = Paint.Join.ROUND
            }
            canvas.drawPath(linePath, linePaint)
        }

        // Data point markers
        val haloPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.background
            style = Paint.Style.FILL
        }
        val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = accent
            style = Paint.Style.FILL
        }
        val latestRingPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = withAlpha(accent, 0.25f)
            style = Paint.Style.FILL
        }

        for ((index, point) in points.withIndex()) {
            val (x, y) = point
            val isLatest = index == points.lastIndex
            if (isLatest) {
                canvas.drawCircle(x, y, 16f, latestRingPaint)
                canvas.drawCircle(x, y, 10f, haloPaint)
                canvas.drawCircle(x, y, 7f, dotPaint)
            } else {
                canvas.drawCircle(x, y, 8f, haloPaint)
                canvas.drawCircle(x, y, 5.5f, dotPaint)
            }
        }

        return bitmap
    }

    private fun withAlpha(color: Int, alpha: Float): Int {
        val a = (alpha.coerceIn(0f, 1f) * 255).toInt()
        return (color and 0x00FFFFFF) or (a shl 24)
    }

    private fun refreshTarget(size: WidgetSize): Class<*> = when (size) {
        WidgetSize.SMALL -> GpaSmallWidgetProvider::class.java
        WidgetSize.MEDIUM -> GpaMediumWidgetProvider::class.java
        WidgetSize.LARGE -> GpaLargeWidgetProvider::class.java
    }

    private fun refreshRequestCode(size: WidgetSize): Int = when (size) {
        WidgetSize.SMALL -> 1001
        WidgetSize.MEDIUM -> 1002
        WidgetSize.LARGE -> 1003
    }
}
