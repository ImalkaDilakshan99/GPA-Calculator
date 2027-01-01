import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/notifications/app_notifications.dart';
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
    final activeScale = ref.watch(activeGradingScaleProvider);
    final isActive = activeScale.id == scale.id;

    return Scaffold(
      backgroundColor: const Color(0xFF0F111E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F111E),
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Scale Details',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Overview Card ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildOverviewCard(isActive),
            ),
          ),

          // ── Grade Mapping Section ────────────────────────────────────
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Text(
                'Grade to GPA Mapping',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          if (scale.entries.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 32),
                child: Center(
                  child: Text(
                    'No grade entries available for this scale.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: Color(0xFF8E9BAE),
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverToBoxAdapter(
                child: _buildEntriesTable(),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(isActive),
    );
  }

  Widget _buildOverviewCard(bool isActive) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E2648), Color(0xFF141930)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF3861FB).withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x333861FB),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF3861FB).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF3861FB), width: 1),
                ),
                child: Text(
                  scale.isPredefined ? 'PREDEFINED SCALE' : 'CUSTOM SCALE',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3861FB),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(),
              if (isActive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3861FB),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'Active',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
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
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if ((scale.country ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.public_rounded, size: 14, color: Color(0xFF8E9BAE)),
                const SizedBox(width: 4),
                Text(
                  scale.country!,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Color(0xFF8E9BAE),
                  ),
                ),
              ],
            ),
          ],
          if ((scale.university ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.school_rounded, size: 14, color: Color(0xFF8E9BAE)),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    scale.university!,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: Color(0xFF8E9BAE),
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
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                height: 1.4,
                color: Color(0xFFB8C2D3),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _metricPill('Max GPA', scale.maximumGpa.toStringAsFixed(1)),
              _metricPill('Grades', '${scale.entries.length} entries'),
              _metricPill('Passing', scale.passingValue.toStringAsFixed(1)),
              _metricPill(
                'Direction',
                scale.isHigherBetter ? 'Higher is best' : 'Inverted (1.0 best)',
              ),
              _metricPill('Scale Type', _calculationTypeLabel(scale.calculationType)),
              _metricPill('Decimals', '${scale.decimalPlaces} places'),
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

  Widget _metricPill(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0F111E).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF262B42), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              color: Color(0xFF6F7D95),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntriesTable() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF171A2B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF22263C), width: 1),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(flex: 3, child: Text('Grade', style: _headerStyle)),
                Expanded(flex: 3, child: Text('GPA / Points', style: _headerStyle)),
                Expanded(flex: 2, child: Text('Status', style: _headerStyle, textAlign: TextAlign.end)),
              ],
            ),
          ),
          const Divider(color: Color(0xFF22263C), height: 1),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: scale.entries.length,
            separatorBuilder: (context, _) =>
                const Divider(color: Color(0xFF1E2235), height: 1),
            itemBuilder: (context, index) {
              final entry = scale.entries[index];
              return _buildEntryRow(entry);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEntryRow(GradingScaleEntryEntity entry) {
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
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: entry.isPassing
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    entry.grade,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      fontFamily: 'Inter',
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
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    fontFamily: 'Inter',
                  ),
                ),
                if (hasPercentage) ...[
                  const SizedBox(height: 2),
                  Text(
                    _percentageRange(entry),
                    style: const TextStyle(
                      color: Color(0xFF6F7D95),
                      fontSize: 11,
                      fontFamily: 'Inter',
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
                color: entry.isPassing
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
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

  Widget _buildBottomBar(bool isActive) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: Color(0xFF141726),
          border: Border(top: BorderSide(color: Color(0xFF22263C), width: 1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF8E9BAE),
                  side: const BorderSide(color: Color(0xFF3A405B), width: 1.2),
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
                  style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3861FB),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFF252B45),
                  disabledForegroundColor: const Color(0xFF8E9BAE),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: (isActive || _isSelecting)
                    ? null
                    : () => _showScaleSelectionConfirmDialog(context),
                child: _isSelecting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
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
                              fontFamily: 'Inter',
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
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF171A2B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF262B42), width: 1),
          ),
          title: Text(
            'Select "${scale.name}"?',
            style: const TextStyle(
              fontFamily: 'Inter',
              color: Colors.white,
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
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: Color(0xFF8E9BAE),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F111E),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF262B42)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• Apply to Future Subjects (Recommended)',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: Color(0xFF3861FB),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Leaves historical subject grade points untouched, avoiding changes to past semester results.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: Color(0xFF8E9BAE),
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '• Recalculate Existing Subjects',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: Color(0xFFFF9800),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Remaps matching letter grades on existing subjects to the new scale points.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: Color(0xFF8E9BAE),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF3861FB),
                          side: const BorderSide(
                            color: Color(0xFF3861FB),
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
                          backgroundColor: const Color(0xFF3861FB),
                          foregroundColor: Colors.white,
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
                    foregroundColor: const Color(0xFF8E9BAE),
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

  static const _headerStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: Color(0xFF8E9BAE),
  );
}
