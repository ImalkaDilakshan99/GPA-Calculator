import 'package:flutter/material.dart';
import 'package:gpa_calculator/core/theme/app_colors.dart';
import 'package:gpa_calculator/core/theme/app_dimensions.dart';
import 'package:gpa_calculator/core/theme/app_theme_extension.dart';

/// Centralized BoxDecoration configurations for cards, containers, and inputs.
///
/// Prefer the context-aware `*Of(context)` helpers so decorations adapt
/// automatically to Light Mode, Dark Mode, and the active Accent Palette.
abstract final class AppDecorations {
  // ── Theme-Aware Decoration Builders ────────────────────────────────

  /// Standard surface card decoration adapting to current theme.
  static BoxDecoration cardOf(BuildContext context) {
    final c = context.appColors;
    return BoxDecoration(
      color: c.surface,
      borderRadius: AppDimensions.borderRadiusLg,
      border: Border.all(color: c.borderSubtle, width: 1),
      boxShadow: context.isDarkMode
          ? null
          : [
              BoxShadow(
                color: c.shadow,
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
    );
  }

  /// Elevated / interactive card decoration adapting to current theme.
  static BoxDecoration cardElevatedOf(BuildContext context) {
    final c = context.appColors;
    return BoxDecoration(
      color: c.surfaceVariant,
      borderRadius: AppDimensions.borderRadiusLg,
      border: Border.all(color: c.border, width: 1),
    );
  }

  /// Stat tile container decoration adapting to current theme.
  static BoxDecoration statTileOf(BuildContext context) {
    final c = context.appColors;
    return BoxDecoration(
      color: c.surfaceVariant,
      borderRadius: AppDimensions.borderRadiusMd,
      border: Border.all(color: c.borderSubtle, width: 1),
    );
  }

  /// Hero card banner decoration using the active primary accent.
  static BoxDecoration heroCardOf(BuildContext context) {
    return BoxDecoration(
      color: context.colorScheme.primary,
      borderRadius: AppDimensions.borderRadiusLg,
    );
  }

  /// Circular hero icon container using the active primary accent.
  static BoxDecoration heroCircleOf(BuildContext context) {
    return BoxDecoration(
      color: context.colorScheme.primary,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: context.colorScheme.primary.withValues(alpha: 0.30),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  /// Counter container (e.g. credits counter in AddSubject).
  static BoxDecoration counterBoxOf(BuildContext context) {
    final c = context.appColors;
    return BoxDecoration(
      color: c.surfaceVariant,
      borderRadius: AppDimensions.borderRadiusMd,
      border: Border.all(color: c.border, width: 1),
    );
  }

  /// Navigation / Menu bar capsule container adapting to current theme.
  static BoxDecoration navBarOf(BuildContext context) {
    final c = context.appColors;
    return BoxDecoration(
      color: c.navBarSurface,
      borderRadius: AppDimensions.borderRadiusFull,
      border: Border.all(color: c.borderSubtle, width: 1),
      boxShadow: [
        BoxShadow(
          color: c.shadow,
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  /// Active nav bar item indicator using the active primary accent.
  static BoxDecoration navBarActiveItemOf(BuildContext context) {
    return BoxDecoration(
      color: context.colorScheme.primary,
      borderRadius: AppDimensions.borderRadiusXl,
    );
  }

  /// Accent-bordered highlight card (e.g. active grading scale banner).
  static BoxDecoration accentBannerOf(BuildContext context) {
    final primary = context.colorScheme.primary;
    final c = context.appColors;
    return BoxDecoration(
      gradient: LinearGradient(
        colors: context.isDarkMode
            ? [
                Color.alphaBlend(primary.withValues(alpha: 0.22), c.surface),
                c.surface,
              ]
            : [
                Color.alphaBlend(primary.withValues(alpha: 0.10), c.surface),
                c.surface,
              ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: primary.withValues(alpha: context.isDarkMode ? 0.5 : 0.4),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: context.isDarkMode ? 0.20 : 0.10),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // ── Shared Grade / Badge Builders ──────────────────────────────────

  /// Circular grade indicator badge.
  static BoxDecoration gradeBadge(Color color) {
    return BoxDecoration(
      color: color,
      shape: BoxShape.circle,
    );
  }

  /// Rounded rectangle grade badge (e.g. in semester subject list).
  static BoxDecoration gradeBadgeRounded(Color color) {
    return BoxDecoration(
      color: color,
      borderRadius: AppDimensions.borderRadiusSm,
    );
  }

  /// GPA status pill badge with tinted background.
  static BoxDecoration gpaStatusPill(Color statusColor) {
    return BoxDecoration(
      color: statusColor.withValues(alpha: 0.15),
      borderRadius: AppDimensions.borderRadiusMd,
      border: Border.all(color: statusColor.withValues(alpha: 0.3)),
    );
  }

  // ── Legacy Static Decorations (Dark Defaults) ──────────────────────

  static final BoxDecoration card = BoxDecoration(
    color: AppColors.surface,
    borderRadius: AppDimensions.borderRadiusMd,
    border: Border.all(color: AppColors.borderSubtle, width: 1),
  );

  static final BoxDecoration cardElevated = BoxDecoration(
    color: AppColors.surfaceVariant,
    borderRadius: AppDimensions.borderRadiusMd,
    border: Border.all(color: AppColors.border, width: 1),
  );

  static final BoxDecoration statTile = BoxDecoration(
    color: AppColors.surfaceVariant,
    borderRadius: AppDimensions.borderRadiusMd,
    border: Border.all(color: AppColors.borderSubtle, width: 1),
  );

  static const BoxDecoration heroCard = BoxDecoration(
    color: AppColors.primary,
    borderRadius: AppDimensions.borderRadiusMd,
  );

  static const BoxDecoration heroCircle = BoxDecoration(
    color: AppColors.primary,
    shape: BoxShape.circle,
  );

  static final BoxDecoration counterBox = BoxDecoration(
    color: AppColors.surfaceVariant,
    borderRadius: AppDimensions.borderRadiusMd,
    border: Border.all(color: AppColors.border, width: 1),
  );

  static final BoxDecoration navBar = BoxDecoration(
    color: AppColors.surfaceVariant,
    borderRadius: AppDimensions.borderRadiusFull,
    border: Border.all(color: AppColors.borderSubtle, width: 1),
    boxShadow: const [
      BoxShadow(
        color: Color(0x33000000),
        blurRadius: 16,
        offset: Offset(0, 4),
      ),
    ],
  );

  static const BoxDecoration navBarActiveItem = BoxDecoration(
    color: AppColors.primary,
    borderRadius: AppDimensions.borderRadiusXl,
  );
}
