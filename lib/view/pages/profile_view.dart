import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/notifications/app_notifications.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:gpa_calculator/viewModels/dashboard_view_model.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semestersAsync = ref.watch(semestersStreamProvider);
    final cumulativeResult = ref.watch(cumulativeGpaProvider);
    final cumulativeGpa = cumulativeResult.gpa;
    final totalCredits = cumulativeResult.totalCredits;

    final c = context.appColors;
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Profile', style: textTheme.headlineMedium),
      ),
      body: SingleChildScrollView(
        padding: AppDimensions.paddingScreenAll,
        child: Column(
          children: [
            // User Avatar & Name Header
            Center(
              child: Column(
                children: [
                  SizedBox(
                    width: 124,
                    height: 124,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Avatar with accent glowing ring
                        Container(
                          width: 114,
                          height: 114,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.primary,
                              width: 3.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: colorScheme.primary
                                    .withValues(alpha: context.isDarkMode ? 0.42 : 0.25),
                                blurRadius: 24,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/profile_avatar.png',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: c.surfaceVariant,
                                  child: Icon(
                                    Icons.person_rounded,
                                    size: 56,
                                    color: c.textSecondary,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        // Edit Button Badge at bottom-right
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: c.surfaceVariant,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: c.border,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: c.shadow,
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.edit,
                              size: 16,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimensions.lg),

                  // Name
                  Text(
                    'Alex Rivera',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),

                  const SizedBox(height: AppDimensions.xxs),

                  // Major
                  Text(
                    'Computer Science Major',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                  ),

                  const SizedBox(height: AppDimensions.xs),

                  // University & Class
                  Text(
                    'Stanford University • Class of 2025',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 13,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.xxl),

            // Academic Metrics Row
            Row(
              children: [
                Expanded(
                  child: _metricTile(
                    context: context,
                    label: 'Cumulative GPA',
                    value: cumulativeGpa.toStringAsFixed(2),
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppDimensions.md),
                Expanded(
                  child: semestersAsync.when(
                    data: (semesters) => _metricTile(
                      context: context,
                      label: 'Semesters',
                      value: semesters.length.toString(),
                      color: colorScheme.secondary,
                    ),
                    loading: () => _metricTile(
                      context: context,
                      label: 'Semesters',
                      value: '...',
                      color: colorScheme.secondary,
                    ),
                    error: (err, stack) => _metricTile(
                      context: context,
                      label: 'Semesters',
                      value: '0',
                      color: colorScheme.secondary,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.md),
                Expanded(
                  child: _metricTile(
                    context: context,
                    label: 'Credits',
                    value: totalCredits.toStringAsFixed(0),
                    color: AppColors.success,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppDimensions.xxl),

            // Academic Information Section
            Container(
              decoration: AppDecorations.cardOf(context),
              padding: AppDimensions.paddingCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Academic Details', style: textTheme.titleMedium),
                  const SizedBox(height: AppDimensions.md),
                  _infoRow(context, Icons.school_outlined, 'Degree', 'Undergraduate'),
                  Divider(color: c.borderSubtle, height: AppDimensions.lg),
                  _infoRow(context, Icons.domain_outlined, 'Department', 'Faculty of Computing'),
                  Divider(color: c.borderSubtle, height: AppDimensions.lg),
                  _infoRow(context, Icons.calendar_today_outlined, 'Academic Year', '2024 / 2025'),
                  Divider(color: c.borderSubtle, height: AppDimensions.lg),
                  _infoRow(context, Icons.star_outline_rounded, 'Target CGPA', '3.80 / 4.00'),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.xl),

            // Profile Actions
            Container(
              decoration: AppDecorations.cardOf(context),
              padding: AppDimensions.paddingCard,
              child: Column(
                children: [
                  _actionTile(
                    context: context,
                    icon: Icons.badge_outlined,
                    title: 'Student ID & Details',
                    onTap: () {
                      AppNotifications.info(
                        title: 'Student Profile',
                        message: 'Student profile details.',
                      );
                    },
                  ),
                  Divider(color: c.borderSubtle, height: AppDimensions.lg),
                  _actionTile(
                    context: context,
                    icon: Icons.file_download_outlined,
                    title: 'Export Academic Record',
                    onTap: () {
                      AppNotifications.success(
                        title: 'Export Complete',
                        message: 'Academic record exported successfully.',
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _metricTile({
    required BuildContext context,
    required String label,
    required String value,
    required Color color,
  }) {
    final c = context.appColors;

    return Container(
      decoration: AppDecorations.cardOf(context),
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.md,
        horizontal: AppDimensions.sm,
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              color: c.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.xxs),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return Row(
      children: [
        Icon(icon, size: AppDimensions.iconSm, color: colorScheme.primary),
        const SizedBox(width: AppDimensions.md),
        Text(label, style: textTheme.bodyMedium),
        const Spacer(),
        Text(value, style: textTheme.titleSmall),
      ],
    );
  }

  Widget _actionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.borderRadiusSm,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.xs),
        child: Row(
          children: [
            Icon(icon, size: AppDimensions.iconMd, color: colorScheme.primary),
            const SizedBox(width: AppDimensions.md),
            Text(title, style: context.textTheme.bodyLarge),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              size: AppDimensions.iconXs,
              color: c.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
