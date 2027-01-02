import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:gpa_calculator/domain/entities/semester_entity.dart';
import 'package:gpa_calculator/view/pages/components/gpa_circular_progressbar.dart';
import 'package:gpa_calculator/view/pages/profile_view.dart';
import 'package:gpa_calculator/view/pages/semester_add.dart';
import 'package:gpa_calculator/view/pages/semester_view.dart';
import 'package:gpa_calculator/view/pages/settings_view.dart';
import 'package:gpa_calculator/viewModels/dashboard_view_model.dart';

class Dashboard extends ConsumerWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semestersAsync = ref.watch(sortedSemestersProvider);
    final currentSort = ref.watch(semesterSortProvider);
    final cumulativeResult = ref.watch(cumulativeGpaProvider);
    final activeScale = ref.watch(activeGradingScaleProvider);
    final profileAsync = ref.watch(studentProfileStreamProvider);

    final c = context.appColors;
    final colorScheme = context.colorScheme;

    final cumulativeGPA = cumulativeResult.gpa;
    final totalCredits = cumulativeResult.totalCredits;
    final totalGradePoints = cumulativeResult.qualityPoints;

    final profileName = profileAsync.value?.name.trim();
    final firstName = (profileName != null && profileName.isNotEmpty)
        ? profileName.split(' ').first
        : 'Alex';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Top Header Bar with Profile & Settings Navigation ─────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dashboard',
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: c.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Welcome back, $firstName',
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Profile navigation button
                        _headerIconButton(
                          context: context,
                          icon: Icons.person_outline_rounded,
                          tooltip: 'Profile',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ProfileView(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 10),
                        // Settings navigation button
                        _headerIconButton(
                          context: context,
                          icon: Icons.settings_rounded,
                          tooltip: 'Settings',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SettingsView(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 12),
            ),

            // ── Circular CGPA Display ─────────────────────────────────
            SliverToBoxAdapter(
              child: Center(
                child: GPACircularProgressBar(
                  gpa: cumulativeGPA,
                  maxGpa: activeScale.maximumGpa,
                  minGpa: activeScale.minimumValue,
                  isHigherBetter: activeScale.isHigherBetter,
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 28),
            ),

            // ── Total Credits & Grade Points Stat Cards ───────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _statTile(
                        context: context,
                        title: 'Total Credits',
                        value: totalCredits % 1 == 0
                            ? totalCredits.toInt().toString()
                            : totalCredits.toStringAsFixed(1),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _statTile(
                        context: context,
                        title: 'Grade Points',
                        value: totalGradePoints.toStringAsFixed(1),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 28),
            ),

            // ── Semester History Header ───────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Semester History',
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    PopupMenuButton<SemesterSortOption>(
                      initialValue: currentSort,
                      tooltip: 'Sort semesters',
                      color: c.surfaceVariant,
                      elevation: 8,
                      offset: const Offset(0, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: c.border, width: 1),
                      ),
                      onSelected: (option) {
                        ref
                            .read(semesterSortProvider.notifier)
                            .setSortOption(option);
                      },
                      itemBuilder: (context) => [
                        _buildSortMenuItem(
                          context: context,
                          option: SemesterSortOption.newestFirst,
                          currentSort: currentSort,
                          icon: Icons.calendar_today_outlined,
                        ),
                        _buildSortMenuItem(
                          context: context,
                          option: SemesterSortOption.oldestFirst,
                          currentSort: currentSort,
                          icon: Icons.history_rounded,
                        ),
                        _buildSortMenuItem(
                          context: context,
                          option: SemesterSortOption.gpaHighToLow,
                          currentSort: currentSort,
                          icon: Icons.trending_up_rounded,
                        ),
                        _buildSortMenuItem(
                          context: context,
                          option: SemesterSortOption.gpaLowToHigh,
                          currentSort: currentSort,
                          icon: Icons.trending_down_rounded,
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: c.surfaceVariant,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: c.border, width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.sort_rounded,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Sort by',
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_drop_down_rounded,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 14),
            ),

            // ── Semester List ─────────────────────────────────────────
            semestersAsync.when(
              data: (semesters) {
                if (semesters.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 48,
                              color: c.textMuted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No semesters added yet.\nTap + to add your first semester.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 14,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _semesterCard(context, ref, semesters[index]),
                    childCount: semesters.length,
                  ),
                );
              },
              loading: () => SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: CircularProgressIndicator(
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ),
              error: (err, stack) => SliverToBoxAdapter(
                child: Center(
                  child: Text(
                    'Error: $err',
                    style: TextStyle(color: colorScheme.error),
                  ),
                ),
              ),
            ),

            // Bottom padding for scroll clearance
            const SliverToBoxAdapter(
              child: SizedBox(height: 90),
            ),
          ],
        ),
      ),

      // ── Floating Action Button (Vibrant Squircle) ─────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SemesterAdd()),
          );
        },
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: context.isDarkMode ? 6 : 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  /// Circular header action icon button (Profile & Settings)
  Widget _headerIconButton({
    required BuildContext context,
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final c = context.appColors;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: c.surfaceVariant,
            shape: BoxShape.circle,
            border: Border.all(color: c.border, width: 1),
          ),
          child: Icon(
            icon,
            size: 21,
            color: c.textPrimary,
          ),
        ),
      ),
    );
  }

  /// Metric stat card (Credits and Grade Points)
  Widget _statTile({
    required BuildContext context,
    required String title,
    required String value,
  }) {
    final c = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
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
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 13,
              color: c.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  /// Individual Semester Card adapting to current theme and accent color.
  Widget _semesterCard(
    BuildContext context,
    WidgetRef ref,
    SemesterEntity semester,
  ) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;

    // Watch subjects and GPA for this semester reactively
    final subjectsAsync = ref.watch(semesterSubjectsStreamProvider(semester.id));
    final subjects = subjectsAsync.value ?? semester.subjects;
    final gpaResult = ref.watch(semesterGpaFromIdProvider(semester.id));
    final semesterGpa = gpaResult.gpa;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(18),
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
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SemesterView(
                    semester: semester.copyWith(subjects: subjects),
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Accent left vertical pill indicator
                  Container(
                    width: 4,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title row: Semester Name & Chevron
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                semester.name,
                                style: TextStyle(
                                  fontFamily: AppTextStyles.fontFamily,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: c.textMuted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // Subtitle row: Year & Semester
                        Text(
                          'Year ${semester.academicYear}, Semester ${semester.semesterNumber}',
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 13,
                            color: c.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        // Metrics row: Credits, Courses, Term GPA
                        Row(
                          children: [
                            // Credits
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Credits',
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 12,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  gpaResult.totalCredits.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 28),
                            // Courses count
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Courses',
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 12,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${subjects.length}',
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // Term GPA
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Term GPA',
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 12,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  semesterGpa.toStringAsFixed(2),
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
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

  /// Builds an individual item in the sort popup menu.
  PopupMenuItem<SemesterSortOption> _buildSortMenuItem({
    required BuildContext context,
    required SemesterSortOption option,
    required SemesterSortOption currentSort,
    required IconData icon,
  }) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;
    final isSelected = option == currentSort;

    return PopupMenuItem<SemesterSortOption>(
      value: option,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: isSelected ? colorScheme.primary : c.textSecondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              option.label,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? colorScheme.primary : c.textPrimary,
              ),
            ),
          ),
          if (isSelected)
            Icon(
              Icons.check_rounded,
              size: 18,
              color: colorScheme.primary,
            ),
        ],
      ),
    );
  }
}
