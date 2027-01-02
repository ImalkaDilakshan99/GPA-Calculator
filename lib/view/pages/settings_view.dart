import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/notifications/app_notifications.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:gpa_calculator/view/pages/grading_scale_management_view.dart';
import 'package:gpa_calculator/viewModels/dashboard_view_model.dart';
import 'package:gpa_calculator/viewModels/theme_view_model.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeScale = ref.watch(activeGradingScaleProvider);
    final themeSettings = ref.watch(themeSettingsProvider);
    final themeNotifier = ref.read(themeSettingsProvider.notifier);

    final c = context.appColors;
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final accentTextColor =
        themeSettings.accentPalette.accentFor(context.theme.brightness);

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: textTheme.headlineMedium),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: AppDimensions.paddingScreenAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Grading Scale
            Text('Grading System', style: textTheme.titleMedium),
            const SizedBox(height: AppDimensions.sm),
            Container(
              decoration: AppDecorations.cardOf(context),
              padding: AppDimensions.paddingCard,
              child: Column(
                children: [
                  _settingTile(
                    context: context,
                    icon: Icons.grade_outlined,
                    title: 'GPA Grading Scale',
                    subtitle: activeScale.name,
                    trailing: Text(
                      '${activeScale.maximumGpa.toStringAsFixed(1)} Max',
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        color: accentTextColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const GradingScaleManagementView(),
                        ),
                      );
                    },
                  ),
                  Divider(
                    color: c.borderSubtle,
                    height: AppDimensions.lg,
                  ),
                  _settingTile(
                    context: context,
                    icon: Icons.calculate_outlined,
                    title: 'GPA Calculation Mode',
                    subtitle: 'Weighted by Course Credit Hours',
                    trailing: const Text(
                      'Active',
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.xxl),

            // Section 2: Appearance & Theme Customization
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Appearance', style: textTheme.titleMedium),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_modeLabel(themeSettings.themeMode)} • ${themeSettings.accentPalette.label}',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: accentTextColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.sm),
            Container(
              decoration: AppDecorations.cardOf(context),
              padding: const EdgeInsets.all(AppDimensions.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Appearance Mode Selector
                  Row(
                    children: [
                      Icon(
                        Icons.contrast_rounded,
                        size: AppDimensions.iconSm,
                        color: accentTextColor,
                      ),
                      const SizedBox(width: AppDimensions.sm),
                      Text('Theme Mode', style: textTheme.titleSmall),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.md),
                  _AppearanceModeSelector(
                    selectedMode: themeSettings.themeMode,
                    onModeSelected: themeNotifier.setThemeMode,
                  ),

                  Divider(
                    color: c.borderSubtle,
                    height: AppDimensions.xxl,
                  ),

                  // Accent Palette Selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.palette_outlined,
                            size: AppDimensions.iconSm,
                            color: accentTextColor,
                          ),
                          const SizedBox(width: AppDimensions.sm),
                          Text('Accent Palette', style: textTheme.titleSmall),
                        ],
                      ),
                      Text(
                        themeSettings.accentPalette.hexCode,
                        style: textTheme.bodySmall?.copyWith(
                          color: c.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.md),
                  _AccentPaletteSelector(
                    selectedPalette: themeSettings.accentPalette,
                    onPaletteSelected: themeNotifier.setAccentPalette,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.xxl),

            // Section 3: Data Management
            Text('Data Management', style: textTheme.titleMedium),
            const SizedBox(height: AppDimensions.sm),
            Container(
              decoration: AppDecorations.cardOf(context),
              padding: AppDimensions.paddingCard,
              child: Column(
                children: [
                  _settingTile(
                    context: context,
                    icon: Icons.restart_alt_outlined,
                    title: 'Reset Semester Data',
                    subtitle: 'Clear all semesters and subject entries',
                    titleColor: colorScheme.error,
                    onTap: () => _confirmResetDialog(context, ref),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.xxl),

            // Section 4: About
            Text('About', style: textTheme.titleMedium),
            const SizedBox(height: AppDimensions.sm),
            Container(
              decoration: AppDecorations.cardOf(context),
              padding: AppDimensions.paddingCard,
              child: Column(
                children: [
                  _settingTile(
                    context: context,
                    icon: Icons.info_outline,
                    title: 'App Version',
                    subtitle: 'GPA Calculator v1.1',
                  ),
                  Divider(
                    color: c.borderSubtle,
                    height: AppDimensions.lg,
                  ),
                  _settingTile(
                    context: context,
                    icon: Icons.info_outline_rounded,
                    title: 'About Us',
                    subtitle: 'Learn more about GPA Calculator',
                    onTap: () => _showAboutUsDialog(context),
                  ),
                  Divider(
                    color: c.borderSubtle,
                    height: AppDimensions.lg,
                  ),
                  _settingTile(
                    context: context,
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    subtitle: 'How your data is handled',
                    onTap: () => _showPrivacyPolicyDialog(context),
                  ),
                  Divider(
                    color: c.borderSubtle,
                    height: AppDimensions.lg,
                  ),
                  _settingTile(
                    context: context,
                    icon: Icons.description_outlined,
                    title: 'Terms of Service',
                    subtitle: 'Usage terms and conditions',
                    onTap: () => _showTermsOfServiceDialog(context),
                  ),
                  Divider(
                    color: c.borderSubtle,
                    height: AppDimensions.lg,
                  ),
                  _settingTile(
                    context: context,
                    icon: Icons.star_outline_rounded,
                    title: 'Rate This App',
                    subtitle: 'Enjoying GPA Calculator? Let us know',
                    onTap: () => _showRateAppDialog(context),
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

  static String _modeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'System',
    };
  }

  Widget _settingTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    Color? titleColor,
    VoidCallback? onTap,
  }) {
    final c = context.appColors;
    final accentColor = context.colorScheme.secondary;

    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.borderRadiusSm,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.xs),
        child: Row(
          children: [
            Icon(
              icon,
              size: AppDimensions.iconMd,
              color: titleColor ?? accentColor,
            ),
            const SizedBox(width: AppDimensions.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: titleColor ?? c.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }

  void _showAboutUsDialog(BuildContext context) {
    _showInfoDialog(
      context,
      title: 'About Us',
      icon: Icons.school_rounded,
      content:
          'GPA Calculator is designed to help students track their academic '
          'progress with ease. Calculate semester and cumulative GPA, manage '
          'subjects and credits, and choose from a wide range of grading '
          'scales used around the world.\n\n'
          'Built with a focus on simplicity, accuracy, and a clean experience, '
          'GPA Calculator keeps all of your academic data private and stored '
          'on your device.',
    );
  }

  void _showPrivacyPolicyDialog(BuildContext context) {
    _showInfoDialog(
      context,
      title: 'Privacy Policy',
      icon: Icons.privacy_tip_rounded,
      content:
          'Your privacy is important to us.\n\n'
          '• All semester, subject, and profile data is stored locally on your '
          'device.\n'
          '• We do not collect, transmit, or share your personal or academic '
          'information with third parties.\n'
          '• No account or internet connection is required to use the app.\n'
          '• You can erase all stored data at any time using "Reset Semester '
          'Data" in Settings.\n\n'
          'By using GPA Calculator, you agree to this privacy policy.',
    );
  }

  void _showTermsOfServiceDialog(BuildContext context) {
    _showInfoDialog(
      context,
      title: 'Terms of Service',
      icon: Icons.description_rounded,
      content:
          'By using GPA Calculator, you agree to the following terms:\n\n'
          '• The app is provided for informational and educational purposes '
          'only.\n'
          '• Calculated GPAs are based on the grading scale and data you '
          'provide; always verify official results with your institution.\n'
          '• You are responsible for maintaining your own backups of '
          'important academic records.\n'
          '• The app is provided "as is" without warranties of any kind.\n\n'
          'Thank you for using GPA Calculator.',
    );
  }

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String content,
  }) {
    final c = context.appColors;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(icon, color: context.colorScheme.secondary, size: 22),
              const SizedBox(width: AppDimensions.sm),
              Expanded(child: Text(title)),
            ],
          ),
          content: SingleChildScrollView(
            child: Text(
              content,
              style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Close',
                style: TextStyle(color: c.textSecondary),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showRateAppDialog(BuildContext context) {
    var rating = 0;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Rate This App'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'How would you rate your experience with GPA Calculator?',
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppDimensions.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        tooltip: '$star star${star == 1 ? '' : 's'}',
                        onPressed: () {
                          setDialogState(() => rating = star);
                        },
                        icon: Icon(
                          star <= rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: AppColors.warning,
                          size: 34,
                        ),
                      );
                    }),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Not Now',
                    style: TextStyle(color: context.appColors.textSecondary),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(96, 38),
                  ),
                  onPressed: rating == 0
                      ? null
                      : () {
                          Navigator.of(dialogContext).pop();
                          AppNotifications.success(
                            title: 'Thank You!',
                            message: 'Thanks for rating GPA Calculator.',
                          );
                        },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmResetDialog(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset All Data?'),
          content: const Text(
            'This will permanently delete all added semesters and subject entries from the database.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: c.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
                minimumSize: const Size(80, 38),
              ),
              onPressed: () async {
                try {
                  await deleteAllSemesters(ref);
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  AppNotifications.success(
                    message: 'All data has been reset.',
                  );
                } catch (_) {
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  AppNotifications.error(
                    title: 'Reset Failed',
                    message: 'Unable to reset data. Please try again.',
                  );
                }
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }
}

/// Three-option appearance mode selector (Light, Dark, System).
class _AppearanceModeSelector extends StatelessWidget {
  const _AppearanceModeSelector({
    required this.selectedMode,
    required this.onModeSelected,
  });

  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onModeSelected;

  @override
  Widget build(BuildContext context) {
    const options = [
      (mode: ThemeMode.light, label: 'Light', icon: Icons.light_mode_rounded),
      (mode: ThemeMode.dark, label: 'Dark', icon: Icons.dark_mode_rounded),
      (
        mode: ThemeMode.system,
        label: 'System',
        icon: Icons.brightness_auto_rounded,
      ),
    ];

    final c = context.appColors;
    final colorScheme = context.colorScheme;

    return Row(
      children: [
        for (int i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: AppDimensions.sm),
          Expanded(
            child: _ModeOptionCard(
              label: options[i].label,
              icon: options[i].icon,
              isSelected: selectedMode == options[i].mode,
              onTap: () => onModeSelected(options[i].mode),
              surfaces: c,
              colorScheme: colorScheme,
            ),
          ),
        ],
      ],
    );
  }
}

class _ModeOptionCard extends StatelessWidget {
  const _ModeOptionCard({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.surfaces,
    required this.colorScheme,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final AppSurfaceColors surfaces;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: '$label theme mode',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? colorScheme.primaryContainer
                  : surfaces.surfaceVariant,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? colorScheme.primary : surfaces.borderSubtle,
                width: isSelected ? 1.8 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isSelected
                      ? colorScheme.primary
                      : surfaces.textSecondary,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? colorScheme.primary
                        : surfaces.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Four circular swatches for selecting the active [AccentPalette].
class _AccentPaletteSelector extends StatelessWidget {
  const _AccentPaletteSelector({
    required this.selectedPalette,
    required this.onPaletteSelected,
  });

  final AccentPalette selectedPalette;
  final ValueChanged<AccentPalette> onPaletteSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: AccentPalette.values.map((palette) {
        final isSelected = palette == selectedPalette;
        return Expanded(
          child: Semantics(
            button: true,
            selected: isSelected,
            label: '${palette.label} accent color',
            child: InkWell(
              onTap: () => onPaletteSelected(palette),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeInOutCubic,
                      width: 50,
                      height: 50,
                      padding: EdgeInsets.all(isSelected ? 3.5 : 0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? palette.seedColor
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeInOutCubic,
                        decoration: BoxDecoration(
                          color: palette.seedColor,
                          shape: BoxShape.circle,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: palette.seedColor
                                        .withValues(alpha: 0.42),
                                    blurRadius: 12,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: isSelected
                              ? const Icon(
                                  Icons.check_rounded,
                                  key: ValueKey('selected'),
                                  color: Colors.white,
                                  size: 22,
                                )
                              : const SizedBox.shrink(key: ValueKey('idle')),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      palette.label,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected
                            ? palette.accentFor(context.theme.brightness)
                            : c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
