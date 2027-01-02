package com.example.gpa_calculator.widget

import android.content.Context
import android.content.res.Configuration
import android.graphics.Color
import androidx.annotation.DrawableRes
import com.example.gpa_calculator.R

/** Widget size variants exposed to the Android widget picker. */
enum class WidgetSize {
    SMALL,
    MEDIUM,
    LARGE,
}

/**
 * Centralized widget color palette, aligned with the Flutter app theme.
 * All widget colors are defined here and nowhere else.
 */
data class WidgetPalette(
    val isDark: Boolean,
    @DrawableRes val backgroundRes: Int,
    val background: Int,
    val surface: Int,
    val textPrimary: Int,
    val textSecondary: Int,
    val border: Int,
    val track: Int,
    val fallbackAccent: Int,
) {
    companion object {
        private val dark = WidgetPalette(
            isDark = true,
            backgroundRes = R.drawable.widget_bg_dark,
            background = Color.parseColor("#171A2B"),
            surface = Color.parseColor("#1F2338"),
            textPrimary = Color.parseColor("#E3E1EF"),
            textSecondary = Color.parseColor("#918F9D"),
            border = Color.parseColor("#2B3049"),
            track = Color.parseColor("#2B3049"),
            fallbackAccent = Color.parseColor("#60A5FA"),
        )

        private val light = WidgetPalette(
            isDark = false,
            backgroundRes = R.drawable.widget_bg_light,
            background = Color.parseColor("#FFFFFF"),
            surface = Color.parseColor("#F3F6FC"),
            textPrimary = Color.parseColor("#1A1B26"),
            textSecondary = Color.parseColor("#5C5E6E"),
            border = Color.parseColor("#DCE2EF"),
            track = Color.parseColor("#E3E8F2"),
            fallbackAccent = Color.parseColor("#2563EB"),
        )

        /**
         * Resolves the palette from the saved appearance mode. For `system` mode
         * the current Android night-mode configuration is used.
         */
        fun resolve(context: Context, appearanceMode: String): WidgetPalette {
            val useDark = when (appearanceMode) {
                "light" -> false
                "dark" -> true
                else -> {
                    val nightMode = context.resources.configuration.uiMode and
                        Configuration.UI_MODE_NIGHT_MASK
                    nightMode == Configuration.UI_MODE_NIGHT_YES
                }
            }
            return if (useDark) dark else light
        }

        /** Safely parses a `#RRGGBB` color string. */
        fun parseColor(hex: String?, fallback: Int): Int {
            if (hex.isNullOrBlank()) return fallback
            return try {
                Color.parseColor(hex)
            } catch (_: IllegalArgumentException) {
                fallback
            }
        }
    }
}
