import 'package:flutter/material.dart';
import 'package:gpa_calculator/core/theme/accent_palette.dart';
import 'package:gpa_calculator/core/theme/app_colors.dart';
import 'package:gpa_calculator/core/theme/app_dimensions.dart';
import 'package:gpa_calculator/core/theme/app_text_styles.dart';
import 'package:gpa_calculator/core/theme/app_theme_extension.dart';

/// Centralized Material 3 [ThemeData] builder for the GPA Calculator app.
///
/// Combines an [AccentPalette] seed with crafted dark and light surface
/// palettes so both appearance modes maintain strong contrast and cohesive
/// visual hierarchy.
abstract final class AppTheme {
  /// Default dark theme using the default [AccentPalette.blue] palette.
  static ThemeData get darkTheme => buildDarkTheme(AccentPalette.blue);

  /// Default light theme using the default [AccentPalette.blue] palette.
  static ThemeData get lightTheme => buildLightTheme(AccentPalette.blue);

  /// Builds a Material 3 dark theme driven by the selected [palette].
  static ThemeData buildDarkTheme(AccentPalette palette) {
    final surfaces = AppSurfaceColors.dark;
    final seedScheme = ColorScheme.fromSeed(
      seedColor: palette.seedColor,
      brightness: Brightness.dark,
    );

    final colorScheme = seedScheme.copyWith(
      primary: palette.seedColor,
      onPrimary: Colors.white,
      primaryContainer: palette.seedColor.withValues(alpha: 0.20),
      onPrimaryContainer: palette.darkAccent,
      secondary: palette.darkAccent,
      onSecondary: const Color(0xFF0F111E),
      secondaryContainer: palette.seedColor.withValues(alpha: 0.16),
      onSecondaryContainer: palette.darkAccent,
      surface: surfaces.surface,
      onSurface: surfaces.textPrimary,
      onSurfaceVariant: surfaces.textSecondary,
      surfaceContainerLowest: surfaces.background,
      surfaceContainerLow: surfaces.surface,
      surfaceContainer: surfaces.surfaceVariant,
      surfaceContainerHigh: surfaces.surfaceElevated,
      surfaceContainerHighest: const Color(0xFF2B3049),
      outline: surfaces.border,
      outlineVariant: surfaces.borderSubtle,
      error: AppColors.error,
      onError: AppColors.onError,
    );

    return _buildThemeData(
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      surfaces: surfaces,
      palette: palette,
    );
  }

  /// Builds a Material 3 light theme driven by the selected [palette].
  static ThemeData buildLightTheme(AccentPalette palette) {
    final surfaces = AppSurfaceColors.light;
    final seedScheme = ColorScheme.fromSeed(
      seedColor: palette.seedColor,
      brightness: Brightness.light,
    );

    final colorScheme = seedScheme.copyWith(
      primary: palette.lightAccent,
      onPrimary: Colors.white,
      primaryContainer: palette.seedColor.withValues(alpha: 0.12),
      onPrimaryContainer: palette.lightAccent,
      secondary: palette.lightAccent,
      onSecondary: Colors.white,
      secondaryContainer: palette.seedColor.withValues(alpha: 0.10),
      onSecondaryContainer: palette.lightAccent,
      surface: surfaces.surface,
      onSurface: surfaces.textPrimary,
      onSurfaceVariant: surfaces.textSecondary,
      surfaceContainerLowest: surfaces.surface,
      surfaceContainerLow: const Color(0xFFF9FAFD),
      surfaceContainer: surfaces.surfaceVariant,
      surfaceContainerHigh: surfaces.surfaceElevated,
      surfaceContainerHighest: const Color(0xFFDCE2EF),
      outline: surfaces.border,
      outlineVariant: surfaces.borderSubtle,
      error: AppColors.errorDark,
      onError: AppColors.onError,
    );

    return _buildThemeData(
      brightness: Brightness.light,
      colorScheme: colorScheme,
      surfaces: surfaces,
      palette: palette,
    );
  }

  static ThemeData _buildThemeData({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required AppSurfaceColors surfaces,
    required AccentPalette palette,
  }) {
    final isDark = brightness == Brightness.dark;
    final textTheme = _buildTextTheme(surfaces);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: surfaces.background,
      colorScheme: colorScheme,
      fontFamily: AppTextStyles.fontFamily,
      extensions: [surfaces],
      textTheme: textTheme,

      // ── AppBar Theme ───────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: surfaces.background,
        foregroundColor: surfaces.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
        iconTheme: IconThemeData(color: surfaces.textPrimary),
      ),

      // ── Card Theme ─────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: surfaces.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusLg,
          side: BorderSide(color: surfaces.borderSubtle, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // ── Button Themes ──────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: surfaces.surfaceElevated,
          disabledForegroundColor: surfaces.textMuted,
          elevation: 0,
          minimumSize: const Size(double.infinity, AppDimensions.buttonHeight),
          shape: const RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusMd,
          ),
          padding: AppDimensions.paddingButton,
          textStyle: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusMd,
          ),
          padding: AppDimensions.paddingButton,
          textStyle: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: surfaces.textPrimary,
          side: BorderSide(color: surfaces.border, width: 1.2),
          shape: const RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusMd,
          ),
          padding: AppDimensions.paddingButton,
          textStyle: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.accentFor(brightness),
          shape: const RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusSm,
          ),
          textStyle: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: isDark ? 6 : 3,
        shape: const RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusLg,
        ),
      ),

      // ── Selection Controls ─────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return surfaces.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return surfaces.surfaceElevated;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return surfaces.border;
        }),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(colorScheme.onPrimary),
        side: BorderSide(color: surfaces.border, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return surfaces.textMuted;
        }),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: surfaces.surfaceElevated,
        thumbColor: colorScheme.primary,
        overlayColor: colorScheme.primary.withValues(alpha: 0.16),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: surfaces.progressTrack,
        circularTrackColor: surfaces.progressTrack,
      ),

      // ── Tabs & Chips ───────────────────────────────────────────────
      tabBarTheme: TabBarThemeData(
        labelColor: palette.accentFor(brightness),
        unselectedLabelColor: surfaces.textSecondary,
        indicatorColor: colorScheme.primary,
        dividerColor: surfaces.borderSubtle,
      ),

      chipTheme: ChipThemeData(
        backgroundColor: surfaces.surfaceVariant,
        selectedColor: colorScheme.primaryContainer,
        side: BorderSide(color: surfaces.borderSubtle),
        labelStyle: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: surfaces.textPrimary,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: colorScheme.primary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),

      // ── Navigation Bar Theme ───────────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaces.navBarSurface,
        indicatorColor: colorScheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.primary);
          }
          return IconThemeData(color: surfaces.textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? colorScheme.primary
                : surfaces.textSecondary,
          );
        }),
      ),

      // ── Dialogs, Menus & Sheets ────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: surfaces.surface,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 8 : 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: surfaces.border, width: 1),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaces.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: surfaces.surfaceVariant,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 8 : 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: surfaces.border, width: 1),
        ),
        textStyle: textTheme.bodyMedium?.copyWith(color: surfaces.textPrimary),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaces.surfaceElevated,
        contentTextStyle:
            textTheme.bodyMedium?.copyWith(color: surfaces.textPrimary),
        actionTextColor: palette.accentFor(brightness),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // ── Input Decoration Theme ─────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaces.surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.lg,
          vertical: AppDimensions.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadiusMd,
          borderSide: BorderSide(color: surfaces.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadiusMd,
          borderSide: BorderSide(color: surfaces.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.error, width: 1.8),
        ),
        labelStyle: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: surfaces.textSecondary,
        ),
        floatingLabelStyle: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: colorScheme.primary,
        ),
        hintStyle: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          color: surfaces.textMuted,
          fontSize: 14,
        ),
      ),

      // ── Icons & Dividers ───────────────────────────────────────────
      iconTheme: IconThemeData(
        color: surfaces.textPrimary,
        size: AppDimensions.iconMd,
      ),

      dividerTheme: DividerThemeData(
        color: surfaces.borderSubtle,
        thickness: 1,
        space: AppDimensions.lg,
      ),

      listTileTheme: ListTileThemeData(
        iconColor: palette.accentFor(brightness),
        textColor: surfaces.textPrimary,
      ),
    );
  }

  static TextTheme _buildTextTheme(AppSurfaceColors surfaces) {
    return TextTheme(
      displayLarge: AppTextStyles.displayLarge.copyWith(
        color: surfaces.textPrimary,
      ),
      displayMedium: AppTextStyles.displayMedium.copyWith(
        color: surfaces.textPrimary,
      ),
      displaySmall: AppTextStyles.displaySmall.copyWith(
        color: surfaces.textPrimary,
      ),
      headlineLarge: AppTextStyles.headlineLarge.copyWith(
        color: surfaces.textPrimary,
      ),
      headlineMedium: AppTextStyles.headlineMedium.copyWith(
        color: surfaces.textPrimary,
      ),
      headlineSmall: AppTextStyles.headlineSmall.copyWith(
        color: surfaces.textPrimary,
      ),
      titleLarge: AppTextStyles.titleMedium.copyWith(
        color: surfaces.textPrimary,
      ),
      titleMedium: AppTextStyles.titleMedium.copyWith(
        color: surfaces.textPrimary,
      ),
      titleSmall: AppTextStyles.titleSmall.copyWith(
        color: surfaces.textPrimary,
      ),
      bodyLarge: AppTextStyles.bodyLarge.copyWith(
        color: surfaces.textPrimary,
      ),
      bodyMedium: AppTextStyles.bodyMedium.copyWith(
        color: surfaces.textSecondary,
      ),
      bodySmall: AppTextStyles.bodySmall.copyWith(
        color: surfaces.textSecondary,
      ),
      labelLarge: AppTextStyles.button,
      labelMedium: AppTextStyles.labelMedium.copyWith(
        color: surfaces.textSecondary,
      ),
      labelSmall: AppTextStyles.labelSmall.copyWith(
        color: surfaces.textMuted,
      ),
    );
  }
}
