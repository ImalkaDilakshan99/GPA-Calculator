import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/notifications/app_notifications.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:gpa_calculator/domain/entities/grading_scale_entity.dart';
import 'package:gpa_calculator/domain/entities/grading_scale_entry_entity.dart';
import 'package:gpa_calculator/viewModels/grading_scale_view_model.dart';

/// Detail screen for a grading scale, showing all grade-to-GPA mappings
/// and allowing the user to go back or make this scale the active one.
class GradingScaleDetailView extends ConsumerStatefulWidget {
  final GradingScaleEntity scale;

  const GradingScaleDetailView({super.key, required this.scale});

  @override
  ConsumerState<GradingScaleDetailView> createState() =>
      _GradingScaleDetailViewState();
}

class _GradingScaleDetailViewState
    extends ConsumerState<GradingScaleDetailView> {
  bool _isSelecting = false;

  GradingScaleEntity get scale => widget.scale;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final activeScale = ref.watch(activeGradingScaleProvider);
    final isActive = activeScale.id == scale.id;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Scale Details',
          style: context.textTheme.headlineMedium,
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Overview Card ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildOverviewCard(context, isActive),
            ),
          ),

          // ── Grade Mapping Section ────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Text(
                'Grade to GPA Mapping',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
            ),
          ),

          if (scale.entries.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
                child: Center(
                  child: Text(
                    'No grade entries available for this scale.',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 13,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverToBoxAdapter(
                child: _buildEntriesTable(context),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context, isActive),
    );
  }

  Widget _buildOverviewCard(BuildContext context, bool isActive) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;

    return Container(
      decoration: AppDecorations.accentBannerOf(context),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorScheme.primary, width: 1),
                ),
                child: Text(
                  scale.isPredefined ? 'PREDEFINED SCALE' : 'CUSTOM SCALE',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(),
              if (isActive)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check,
                        size: 14,
                        color: colorScheme.onPrimary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Active',
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            scale.name,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
            ),
          ),
          if ((scale.country ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.public_rounded, size: 14, color: c.textSecondary),
                const SizedBox(width: 4),
                Text(
                  scale.country!,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ],
          if ((scale.university ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.school_rounded, size: 14, color: c.textSecondary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    scale.university!,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 13,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if ((scale.description ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              scale.description!,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 13,
                height: 1.4,
                color: c.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _metricPill(
                context,
                'Max GPA',
                scale.maximumGpa.toStringAsFixed(1),
              ),
              _metricPill(
                context,
                'Grades',
                '${scale.entries.length} entries',
              ),
              _metricPill(
                context,
                'Passing',
                scale.passingValue.toStringAsFixed(1),
              ),
              _metricPill(
                context,
                'Direction',
                scale.isHigherBetter
                    ? 'Higher is best'
                    : 'Inverted (1.0 best)',
              ),
              _metricPill(
                context,
                'Scale Type',
                _calculationTypeLabel(scale.calculationType),
              ),
              _metricPill(
                context,
                'Decimals',
                '${scale.decimalPlaces} places',
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _calculationTypeLabel(String type) {
    switch (type) {
      case 'gpa':
        return 'GPA / Grade Points';
      case 'letter':
        return 'Letter Grades';
      case 'numerical':
        return 'Numerical Marks';
      case 'percentage':
        return 'Percentage (%)';
      case 'inverted':
        return 'Inverted Numerical';
      case 'custom':
        return 'Custom System';
      default:
        return type;
    }
  }

  Widget _metricPill(BuildContext context, String label, String value) {
    final c = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.background.withValues(alpha: context.isDarkMode ? 0.6 : 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 10,
              color: c.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntriesTable(BuildContext context) {
    final c = context.appColors;
    final headerStyle = TextStyle(
      fontFamily: AppTextStyles.fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.bold,
      color: c.textSecondary,
    );

    return Container(
      decoration: AppDecorations.cardOf(context),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(flex: 3, child: Text('Grade', style: headerStyle)),
                Expanded(
                  flex: 3,
                  child: Text('GPA / Points', style: headerStyle),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Status',
                    style: headerStyle,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: c.border, height: 1),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: scale.entries.length,
            separatorBuilder: (context, _) =>
                Divider(color: c.borderSubtle, height: 1),
            itemBuilder: (context, index) {
              final entry = scale.entries[index];
              return _buildEntryRow(context, entry);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEntryRow(
    BuildContext context,
    GradingScaleEntryEntity entry,
  ) {
    final c = context.appColors;

    final hasPercentage =
        entry.minimumPercentage != null || entry.maximumPercentage != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color:
                        entry.isPassing ? AppColors.success : AppColors.error,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    entry.grade,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      fontFamily: AppTextStyles.fontFamily,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.gradePoint.toStringAsFixed(2),
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    fontFamily: AppTextStyles.fontFamily,
                  ),
                ),
                if (hasPercentage) ...[
                  const SizedBox(height: 2),
                  Text(
                    _percentageRange(entry),
                    style: TextStyle(
                      color: c.textMuted,
                      fontSize: 11,
                      fontFamily: AppTextStyles.fontFamily,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              entry.isPassing ? 'Pass' : 'Fail',
              textAlign: TextAlign.end,
              style: TextStyle(
                color: entry.isPassing ? AppColors.success : AppColors.error,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: AppTextStyles.fontFamily,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _percentageRange(GradingScaleEntryEntity entry) {
    final min = entry.minimumPercentage;
    final max = entry.maximumPercentage;
    if (min != null && max != null) {
      return '${min.toStringAsFixed(0)}% – ${max.toStringAsFixed(0)}%';
    }
    if (min != null) return '≥ ${min.toStringAsFixed(0)}%';
    if (max != null) return '≤ ${max.toStringAsFixed(0)}%';
    return '';
  }

  Widget _buildBottomBar(BuildContext context, bool isActive) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.borderSubtle, width: 1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.textSecondary,
                  side: BorderSide(color: c.border, width: 1.2),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _isSelecting
                    ? null
                    : () => Navigator.of(context).pop(),
                child: const Text(
                  'Back',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  disabledBackgroundColor: c.surfaceElevated,
                  disabledForegroundColor: c.textMuted,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: (isActive || _isSelecting)
                    ? null
                    : () => _showScaleSelectionConfirmDialog(context),
                child: _isSelecting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onPrimary,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isActive
                                ? Icons.check_circle_rounded
                                : Icons.check_rounded,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isActive ? 'Currently Active' : 'Select This Scale',
                            style: const TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showScaleSelectionConfirmDialog(BuildContext context) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Select "${scale.name}"?',
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              color: c.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You are changing your active grading scale to ${scale.name} (Max ${scale.maximumGpa.toStringAsFixed(1)}).\n\nHow would you like to handle your existing semester subjects?',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  color: c.textSecondary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• Apply to Future Subjects (Recommended)',
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Leaves historical subject grade points untouched, avoiding changes to past semester results.',
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        color: c.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      '• Recalculate Existing Subjects',
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        color: AppColors.warning,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Remaps matching letter grades on existing subjects to the new scale points.',
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        color: c.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorScheme.primary,
                          side: BorderSide(
                            color: colorScheme.primary,
                            width: 1.4,
                          ),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          Navigator.of(dialogContext).pop();
                          await _selectScale(recalculateExisting: false);
                        },
                        child: const Text(
                          'Future Only',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          elevation: 2,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          Navigator.of(dialogContext).pop();
                          await _selectScale(recalculateExisting: true);
                        },
                        child: const Text(
                          'Recalculate All',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: c.textSecondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectScale({required bool recalculateExisting}) async {
    setState(() => _isSelecting = true);
    try {
      await setActiveGradingScale(
        ref,
        scale.id,
        recalculateExisting: recalculateExisting,
      );
      if (mounted) {
        Navigator.of(context).pop(
          recalculateExisting
              ? 'Switched to ${scale.name} and recalculated records'
              : 'Switched to ${scale.name} (Future subjects only)',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSelecting = false);
        AppNotifications.error(
          title: 'Selection Failed',
          message: 'Unable to select grading scale. Please try again.',
        );
      }
    }
  }
}
