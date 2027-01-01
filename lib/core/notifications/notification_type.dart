import 'package:flutter/material.dart';
import 'package:gpa_calculator/core/theme/app_colors.dart';

/// Semantic notification types supported by the application.
enum AppNotificationType {
  success,
  error,
  warning,
  info,
}

extension AppNotificationTypeX on AppNotificationType {
  /// Default title shown when a call site does not provide one.
  String get defaultTitle {
    return switch (this) {
      AppNotificationType.success => 'Success',
      AppNotificationType.error => 'Operation Failed',
      AppNotificationType.warning => 'Warning',
      AppNotificationType.info => 'Information',
    };
  }

  /// Icon representing the notification type.
  IconData get icon {
    return switch (this) {
      AppNotificationType.success => Icons.check_circle_rounded,
      AppNotificationType.error => Icons.error_rounded,
      AppNotificationType.warning => Icons.warning_amber_rounded,
      AppNotificationType.info => Icons.info_rounded,
    };
  }

  /// Accent color pulled from the centralized palette.
  Color get accentColor {
    return switch (this) {
      AppNotificationType.success => AppColors.success,
      AppNotificationType.error => AppColors.error,
      AppNotificationType.warning => AppColors.warning,
      AppNotificationType.info => AppColors.info,
    };
  }

  /// How long the notification stays visible before auto dismissal.
  Duration get defaultDuration {
    return switch (this) {
      AppNotificationType.success => const Duration(seconds: 3),
      AppNotificationType.info => const Duration(seconds: 3),
      AppNotificationType.warning => const Duration(seconds: 4),
      AppNotificationType.error => const Duration(seconds: 5),
    };
  }
}
