import 'package:flutter/material.dart';
import 'package:gpa_calculator/core/notifications/notification_type.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:toastification/toastification.dart';

/// Centralized entry point for all user-facing notifications.
///
/// Notifications are rendered through the global [ToastificationWrapper]
/// overlay, so they can be triggered from views, view models, or services
/// without needing a [BuildContext]. Only one notification is displayed at a
/// time to avoid stacking, and identical messages shown in quick succession
/// are ignored.
abstract final class AppNotifications {
  static String? _lastSignature;
  static DateTime? _lastShownAt;

  static const Duration _dedupeWindow = Duration(milliseconds: 1200);

  static void success({
    String title = 'Success',
    required String message,
    Duration? duration,
    bool showCloseButton = true,
  }) {
    _show(
      type: AppNotificationType.success,
      title: title,
      message: message,
      duration: duration,
      showCloseButton: showCloseButton,
    );
  }

  static void error({
    String title = 'Operation Failed',
    required String message,
    Duration? duration,
    bool showCloseButton = true,
  }) {
    _show(
      type: AppNotificationType.error,
      title: title,
      message: message,
      duration: duration,
      showCloseButton: showCloseButton,
    );
  }

  static void warning({
    String title = 'Warning',
    required String message,
    Duration? duration,
    bool showCloseButton = true,
  }) {
    _show(
      type: AppNotificationType.warning,
      title: title,
      message: message,
      duration: duration,
      showCloseButton: showCloseButton,
    );
  }

  static void info({
    String title = 'Information',
    required String message,
    Duration? duration,
    bool showCloseButton = true,
  }) {
    _show(
      type: AppNotificationType.info,
      title: title,
      message: message,
      duration: duration,
      showCloseButton: showCloseButton,
    );
  }

  /// Dismisses any notification currently on screen.
  static void dismissAll() {
    try {
      toastification.dismissAll(delayForAnimation: false);
    } catch (_) {
      // Overlay is not mounted; nothing to dismiss.
    }
  }

  static void _show({
    required AppNotificationType type,
    required String title,
    required String message,
    Duration? duration,
    required bool showCloseButton,
  }) {
    final now = DateTime.now();
    final signature = '${type.name}|$title|$message';
    if (_lastSignature == signature &&
        _lastShownAt != null &&
        now.difference(_lastShownAt!) < _dedupeWindow) {
      return;
    }
    _lastSignature = signature;
    _lastShownAt = now;

    final effectiveDuration = duration ?? type.defaultDuration;

    try {
      // Never stack notifications on top of each other.
      toastification.dismissAll(delayForAnimation: false);
      toastification.showCustom(
        alignment: Alignment.topCenter,
        autoCloseDuration: effectiveDuration,
        animationDuration: const Duration(milliseconds: 260),
        builder: (context, item) => _AppToastWidget(
          type: type,
          title: title,
          message: message,
          duration: effectiveDuration,
          showCloseButton: showCloseButton,
          onDismiss: () => toastification.dismiss(item),
        ),
      );
    } catch (_) {
      // Overlay unavailable (e.g. app not yet mounted); fail silently so
      // notifications never crash an operation.
    }
  }
}

class _AppToastWidget extends StatelessWidget {
  const _AppToastWidget({
    required this.type,
    required this.title,
    required this.message,
    required this.duration,
    required this.showCloseButton,
    required this.onDismiss,
  });

  final AppNotificationType type;
  final String title;
  final String message;
  final Duration duration;
  final bool showCloseButton;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final accent = type.accentColor;

    final surface = isDark ? AppColors.surfaceElevated : AppColors.lightSurface;
    final textPrimary =
        isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.textSecondary : AppColors.lightTextSecondary;

    final background = Color.alphaBlend(
      accent.withValues(alpha: isDark ? 0.16 : 0.09),
      surface,
    );

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                color: background,
                borderRadius: AppDimensions.borderRadiusLg,
                border: Border.all(
                  color: accent.withValues(alpha: isDark ? 0.45 : 0.35),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
                    blurRadius: 24,
                    spreadRadius: -4,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: isDark ? 0.20 : 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            type.icon,
                            color: accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.md),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  title,
                                  style: AppTextStyles.titleSmall.copyWith(
                                    color: textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: AppDimensions.xxs),
                                Text(
                                  message,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: textSecondary,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (showCloseButton) ...[
                          const SizedBox(width: AppDimensions.xs),
                          IconButton(
                            tooltip: 'Dismiss',
                            onPressed: onDismiss,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: textSecondary,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Subtle auto-dismiss progress indicator.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: SizedBox(
                        height: 3,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 1.0, end: 0.0),
                          duration: duration,
                          curve: Curves.linear,
                          builder: (context, value, _) {
                            return FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: value,
                              child: Container(
                                color: accent.withValues(alpha: 0.8),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
