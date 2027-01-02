import 'package:flutter/material.dart';
import 'package:gpa_calculator/core/theme/app_colors.dart';

/// Theme-aware surface, border, and typography tokens complementing Material 3's
/// [ColorScheme].
///
/// Use `context.appColors` inside widgets so custom cards, dividers, stat tiles,
/// and secondary text automatically adapt between Light Mode and Dark Mode.
@immutable
class AppSurfaceColors extends ThemeExtension<AppSurfaceColors> {
  const AppSurfaceColors({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.surfaceElevated,
    required this.border,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textDisabled,
    required this.progressTrack,
    required this.shadow,
    required this.navBarSurface,
  });

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color surfaceElevated;
  final Color border;
  final Color borderSubtle;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textDisabled;
  final Color progressTrack;
  final Color shadow;
  final Color navBarSurface;

  /// Dark surface palette preserving the app's signature deep-navy identity.
  static const AppSurfaceColors dark = AppSurfaceColors(
    background: AppColors.darkScaffold,
    surface: AppColors.darkCard,
    surfaceVariant: AppColors.darkSurfaceAlt,
    surfaceElevated: AppColors.surfaceElevated,
    border: AppColors.darkBorder,
    borderSubtle: AppColors.darkBorderSubtle,
    textPrimary: AppColors.textWhite,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    textDisabled: AppColors.textDisabled,
    progressTrack: AppColors.darkProgressTrack,
    shadow: Color(0x4D000000),
    navBarSurface: AppColors.darkSurfaceAlt,
  );

  /// Carefully designed light surface palette (cool soft gray canvas + crisp
  /// white cards) with strong contrast and visual hierarchy.
  static const AppSurfaceColors light = AppSurfaceColors(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceVariant: AppColors.lightSurfaceVariant,
    surfaceElevated: AppColors.lightSurfaceElevated,
    border: AppColors.lightBorder,
    borderSubtle: AppColors.lightBorderSubtle,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    textDisabled: AppColors.lightTextDisabled,
    progressTrack: AppColors.lightProgressTrack,
    shadow: Color(0x14121629),
    navBarSurface: AppColors.lightSurface,
  );

  @override
  AppSurfaceColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? surfaceElevated,
    Color? border,
    Color? borderSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textDisabled,
    Color? progressTrack,
    Color? shadow,
    Color? navBarSurface,
  }) {
    return AppSurfaceColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textDisabled: textDisabled ?? this.textDisabled,
      progressTrack: progressTrack ?? this.progressTrack,
      shadow: shadow ?? this.shadow,
      navBarSurface: navBarSurface ?? this.navBarSurface,
    );
  }

  @override
  AppSurfaceColors lerp(ThemeExtension<AppSurfaceColors>? other, double t) {
    if (other is! AppSurfaceColors) return this;
    return AppSurfaceColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      navBarSurface: Color.lerp(navBarSurface, other.navBarSurface, t)!,
    );
  }
}

/// Convenience extensions for accessing theme tokens cleanly in widgets.
extension AppThemeContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  AppSurfaceColors get appColors =>
      Theme.of(this).extension<AppSurfaceColors>() ??
      (isDarkMode ? AppSurfaceColors.dark : AppSurfaceColors.light);
}
