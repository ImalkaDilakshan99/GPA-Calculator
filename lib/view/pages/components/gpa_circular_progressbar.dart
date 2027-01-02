import 'dart:math';

import 'package:flutter/material.dart';
import 'package:gpa_calculator/core/theme/theme.dart';

/// Helper model encapsulating dynamic colors and label for each GPA range.
class _GpaTheme {
  final Color arcColor;
  final Color pillBg;
  final Color pillBorder;
  final Color pillText;
  final String label;

  const _GpaTheme({
    required this.arcColor,
    required this.pillBg,
    required this.pillBorder,
    required this.pillText,
    required this.label,
  });
}

class GPACircularProgressBar extends StatelessWidget {
  final double gpa;
  final double maxGpa;
  final double minGpa;
  final bool isHigherBetter;

  const GPACircularProgressBar({
    super.key,
    required this.gpa,
    this.maxGpa = 4.0,
    this.minGpa = 0.0,
    this.isHigherBetter = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final isDark = context.isDarkMode;

    final range = (maxGpa - minGpa).abs();
    final percentage = gpa <= 0.0
        ? 0.0
        : (isHigherBetter
                ? (range > 0 ? (gpa - minGpa) / range : 0.0)
                : (range > 0 ? (maxGpa - gpa) / range : 0.0))
            .clamp(0.0, 1.0);
    final theme = _getGpaTheme(
      gpa,
      maxGpa,
      minGpa: minGpa,
      isHigherBetter: isHigherBetter,
      isDark: isDark,
      primaryAccent: context.colorScheme.primary,
    );

    return SizedBox(
      width: 210,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Circular Progress Painter
          CustomPaint(
            size: const Size(210, 210),
            painter: CircularProgressPainter(
              percentage: percentage,
              backgroundColor: c.progressTrack,
              progressColor: theme.arcColor,
              strokeWidth: 14.0,
            ),
            isComplex: true,
            willChange: false,
          ),
          // Center Content
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'TOTAL CGPA',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c.textMuted,
                  letterSpacing: 0.8,
                ),
              ),

              const SizedBox(height: 4),

              // GPA Value
              Text(
                gpa.toStringAsFixed(2),
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 50,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                  letterSpacing: -1.0,
                ),
              ),

              const SizedBox(height: 6),

              // Dynamic status pill badge with matching color theme
              Container(
                decoration: BoxDecoration(
                  color: theme.pillBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.pillBorder, width: 1),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                child: Text(
                  theme.label,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.pillText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Returns theme-aware colors and labels mapped to the GPA performance tier.
  static _GpaTheme _getGpaTheme(
    double gpa,
    double maxGpa, {
    double minGpa = 0.0,
    bool isHigherBetter = true,
    required bool isDark,
    required Color primaryAccent,
  }) {
    if (gpa <= 0) {
      return _GpaTheme(
        arcColor: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
        pillBg: isDark ? const Color(0xFF181C26) : const Color(0xFFEEF2F7),
        pillBorder: isDark ? const Color(0xFF2A3142) : const Color(0xFFD5DCEB),
        pillText: isDark ? const Color(0xFF94A3B8) : const Color(0xFF525E75),
        label: 'No Grades Yet',
      );
    }

    final range = (maxGpa - minGpa).abs();
    final double ratio;
    if (isHigherBetter) {
      ratio = range > 0 ? ((gpa - minGpa) / range).clamp(0.0, 1.0) : 0.0;
    } else {
      ratio = range > 0 ? ((maxGpa - gpa) / range).clamp(0.0, 1.0) : 0.0;
    }

    if (ratio >= 0.925) {
      // 3.70 - 4.00 on a 4.0 scale: High Distinction (Emerald Green)
      return _GpaTheme(
        arcColor: const Color(0xFF10B981),
        pillBg: isDark ? const Color(0xFF0D2818) : const Color(0xFFD1FAE5),
        pillBorder: isDark ? const Color(0xFF134E2E) : const Color(0xFF6EE7B7),
        pillText: isDark ? const Color(0xFF34D399) : const Color(0xFF047857),
        label: 'High Distinction',
      );
    } else if (ratio >= 0.825) {
      // 3.30 - 3.69 on a 4.0 scale: Distinction (Active Accent Palette)
      return _GpaTheme(
        arcColor: primaryAccent,
        pillBg: primaryAccent.withValues(alpha: isDark ? 0.18 : 0.12),
        pillBorder: primaryAccent.withValues(alpha: isDark ? 0.45 : 0.35),
        pillText: primaryAccent,
        label: 'Distinction',
      );
    } else if (ratio >= 0.675) {
      // 2.70 - 3.29 on a 4.0 scale: Credit (Cyan / Aqua)
      return _GpaTheme(
        arcColor: const Color(0xFF06B6D4),
        pillBg: isDark ? const Color(0xFF082730) : const Color(0xFFCFFAFE),
        pillBorder: isDark ? const Color(0xFF0E4352) : const Color(0xFF67E8F9),
        pillText: isDark ? const Color(0xFF22D3EE) : const Color(0xFF0E7490),
        label: 'Credit',
      );
    } else if (ratio >= 0.50) {
      // 2.00 - 2.69 on a 4.0 scale: Pass (Amber Orange)
      return _GpaTheme(
        arcColor: const Color(0xFFF59E0B),
        pillBg: isDark ? const Color(0xFF2A1C08) : const Color(0xFFFEF3C7),
        pillBorder: isDark ? const Color(0xFF54360B) : const Color(0xFFFCD34D),
        pillText: isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
        label: 'Pass',
      );
    } else {
      // < 2.00 on a 4.0 scale: Needs Improvement (Coral Red)
      return _GpaTheme(
        arcColor: const Color(0xFFEF4444),
        pillBg: isDark ? const Color(0xFF2B1012) : const Color(0xFFFEE2E2),
        pillBorder: isDark ? const Color(0xFF571D21) : const Color(0xFFFCA5A5),
        pillText: isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C),
        label: 'Needs Improvement',
      );
    }
  }
}

// Custom Painter for the circular arc
class CircularProgressPainter extends CustomPainter {
  final double percentage;
  final Color backgroundColor;
  final Color progressColor;
  final double strokeWidth;

  CircularProgressPainter({
    required this.percentage,
    required this.backgroundColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw background circle
    canvas.drawCircle(center, radius, backgroundPaint);

    // Draw progress arc (starts from top = -pi/2)
    final sweepAngle = 2 * pi * percentage;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, // start from top
      sweepAngle, // sweep clockwise
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(CircularProgressPainter oldDelegate) =>
      oldDelegate.percentage != percentage ||
      oldDelegate.progressColor != progressColor ||
      oldDelegate.backgroundColor != backgroundColor;
}
