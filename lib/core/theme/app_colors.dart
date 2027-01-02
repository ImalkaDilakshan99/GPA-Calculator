import 'package:flutter/material.dart';

/// Centralized color constants for the GPA Calculator application.
///
/// Dynamic brand/accent colors are generated via `AccentPalette` and
/// `AppTheme.buildLightTheme` / `AppTheme.buildDarkTheme`.
/// Surface, border, and text tokens are surfaced to widgets through
/// `AppSurfaceColors` (`context.appColors`).
abstract final class AppColors {
  // ── Default Brand / Legacy Constants ───────────────────────────────
  static const Color primary = Color(0xFF3B82F6);
  static const Color primaryLight = Color(0xFF93C5FD);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color secondary = Color(0xFFA5A5FF);
  static const Color secondaryLight = Color(0xFFC2C1FF);
  static const Color secondaryDark = Color(0xFF3D3C8F);
  static const Color onSecondary = Color(0xFF12131C);

  static const Color tertiary = Color(0xFF9F2100);
  static const Color tertiaryLight = Color(0xFFFFB4A3);
  static const Color tertiaryDark = Color(0xFF621100);
  static const Color onTertiary = Color(0xFFFFFFFF);

  // ── Background & Surfaces (Dark — Deep Navy Design Identity) ──────
  static const Color darkScaffold = Color(0xFF0F111E);
  static const Color darkCard = Color(0xFF171A2B);
  static const Color darkSurfaceAlt = Color(0xFF1B1E30);
  static const Color darkBorder = Color(0xFF262B42);
  static const Color darkBorderSubtle = Color(0xFF22263C);
  static const Color darkTextSecondary = Color(0xFF8E9BAE);
  static const Color darkTextMuted = Color(0xFF6F7D95);
  static const Color darkProgressTrack = Color(0xFF1E2238);

  static const Color background = Color(0xFF12131C);
  static const Color surface = Color(0xFF1F1F29);
  static const Color surfaceVariant = Color(0xFF292934);
  static const Color surfaceElevated = Color(0xFF23273E);

  // ── Background & Surfaces (Light) ──────────────────────────────────
  static const Color lightBackground = Color(0xFFF4F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF1F7);
  static const Color lightSurfaceElevated = Color(0xFFE4E8F2);
  static const Color lightBorder = Color(0xFFD5DCEB);
  static const Color lightBorderSubtle = Color(0xFFE4E9F3);
  static const Color lightTextPrimary = Color(0xFF121629);
  static const Color lightTextSecondary = Color(0xFF525E75);
  static const Color lightTextMuted = Color(0xFF738096);
  static const Color lightTextDisabled = Color(0xFF9BA5B7);
  static const Color lightProgressTrack = Color(0xFFE1E7F2);

  // ── Neutral & Borders ──────────────────────────────────────────────
  static const Color neutral = Color(0xFF777683);
  static const Color neutralDark = Color(0xFF2F2F3A);
  static const Color neutralLight = Color(0xFFABAAB7);
  static const Color border = Color(0xFF3F3E4D);
  static const Color borderSubtle = Color(0xFF292934);
  static const Color borderAccent = Color(0xFF7168F6);

  // ── Typography ─────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFE3E1EF);
  static const Color textSecondary = Color(0xFF918F9D);
  static const Color textMuted = Color(0xFF777683);
  static const Color textDisabled = Color(0xFF5E5D69);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textInverted = Color(0xFF12131C);

  // ── Semantic / Functional (GPA Status & Grades) ────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color successDark = Color(0xFF047857);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFF60A5FA);
  static const Color infoDark = Color(0xFF1D4ED8);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color warningDark = Color(0xFFB45309);
  static const Color error = Color(0xFFEF4444);
  static const Color errorDark = Color(0xFFB91C1C);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color gradeF = Color(0xFF212121);
}
