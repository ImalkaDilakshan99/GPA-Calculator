import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/notifications/app_notifications.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:gpa_calculator/domain/entities/semester_entity.dart';
import 'package:gpa_calculator/domain/entities/semester_subject_entity.dart';
import 'package:gpa_calculator/view/pages/add_subject.dart';
import 'package:gpa_calculator/viewModels/dashboard_view_model.dart';

class SemesterView extends ConsumerWidget {
  final SemesterEntity semester;

  const SemesterView({super.key, required this.semester});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch subjects for this semester reactively from the database
    final subjectsAsync = ref.watch(semesterSubjectsStreamProvider(semester.id));

    return subjectsAsync.when(
      data: (subjects) => _buildContent(context, ref, subjects),
      loading: () => Scaffold(
        appBar: AppBar(
          title: Text(semester.name, style: context.textTheme.headlineMedium),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(
          title: Text(semester.name, style: context.textTheme.headlineMedium),
        ),
        body: Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    List<SemesterSubjectEntity> subjects,
  ) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final activeScale = ref.watch(activeGradingScaleProvider);
    final gpaResult = ref.watch(semesterGpaProvider(subjects));
    final totalCredits = gpaResult.totalCredits;
    final currentGpa = gpaResult.gpa;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: AppDimensions.iconSm),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              semester.name,
              style: textTheme.headlineMedium,
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                color: colorScheme.error,
                tooltip: 'Delete Semester',
                onPressed: () => _confirmDeleteSemesterDialog(context, ref),
              ),
            ],
          ),

          // Header Section
          SliverToBoxAdapter(
            child: Padding(
              padding: AppDimensions.paddingScreenAll,
              child: Container(
                decoration: AppDecorations.cardOf(context),
                padding: AppDimensions.paddingCard,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '${semester.academicYear} • Semester ${semester.semesterNumber}',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppDimensions.xs),
                    Text(
                      'Semester GPA',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppDimensions.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          currentGpa.toStringAsFixed(2),
                          style: textTheme.displaySmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                        Text(
                          ' / ${activeScale.maximumGpa.toStringAsFixed(1)}',
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            color: c.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppDimensions.md),

                    Row(
                      children: [
                        Expanded(
                          child: _infoCard(
                            context,
                            'Credits',
                            totalCredits.toStringAsFixed(1),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.md),
                        Expanded(
                          child: _infoCard(
                            context,
                            'Subjects',
                            subjects.length.toString(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Subheader Section
          SliverToBoxAdapter(
            child: Padding(
              padding: AppDimensions.paddingScreen,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Subjects',
                    style: textTheme.headlineSmall,
                  ),
                  Text(
                    subjects.isEmpty
                        ? '0 subjects'
                        : '${subjects.length} subject${subjects.length == 1 ? '' : 's'}',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // List Section
          if (subjects.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppDimensions.huge),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.menu_book_outlined,
                        size: AppDimensions.iconXl,
                        color: c.textMuted,
                      ),
                      const SizedBox(height: AppDimensions.md),
                      Text(
                        'No subjects added yet for this semester.\nTap "Add Subject" below to add a subject.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          color: c.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _subjectCard(context, ref, subjects[index]),
                childCount: subjects.length,
              ),
            ),

          // Bottom padding so content is not hidden by the FAB
          const SliverToBoxAdapter(
            child: SizedBox(height: 80),
          ),
        ],
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        width: double.infinity,
        padding: AppDimensions.paddingHorizontalLg,
        child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                fullscreenDialog: true,
                builder: (context) => AddSubject(initialSemesterId: semester.id),
              ),
            );
          },
          foregroundColor: colorScheme.onPrimary,
          backgroundColor: colorScheme.primary,
          label: const Text('Add Subject'),
          icon: const Icon(Icons.add),
        ),
      ),
    );
  }

  // Helper for info boxes
  Widget _infoCard(BuildContext context, String title, String value) {
    final c = context.appColors;

    return Container(
      padding: AppDimensions.paddingAllSm,
      decoration: AppDecorations.statTileOf(context),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontWeight: FontWeight.bold,
              color: c.textSecondary,
            ),
          ),
          Text(
            value,
            style: context.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  Color _getGradeColor(WidgetRef ref, String grade) {
    final activeGrades = ref.watch(activeGradeDefinitionsProvider);
    final match = activeGrades.where(
      (g) => g.grade.trim().toUpperCase() == grade.trim().toUpperCase(),
    );
    if (match.isNotEmpty) {
      return Color(match.first.colorValue);
    }
    final fallbackMatch = gradeDefinitions.where(
      (g) => g.grade.trim().toUpperCase() == grade.trim().toUpperCase(),
    );
    if (fallbackMatch.isNotEmpty) {
      return Color(fallbackMatch.first.colorValue);
    }
    return AppColors.success;
  }

  // Subject item widget
  Widget _subjectCard(
    BuildContext context,
    WidgetRef ref,
    SemesterSubjectEntity attempt,
  ) {
    final c = context.appColors;
    final textTheme = context.textTheme;
    final gradeName = attempt.grade ?? '?';
    final gradeColor = _getGradeColor(ref, gradeName);
    final subjectName = attempt.subject?.subjectName ?? 'Unnamed Subject';

    return Padding(
      padding: AppDimensions.paddingScreen,
      child: Container(
        decoration: AppDecorations.cardOf(context),
        padding: AppDimensions.paddingCard,
        child: Row(
          children: [
            Container(
              height: AppDimensions.gradeBadgeLarge,
              width: AppDimensions.gradeBadgeLarge,
              alignment: Alignment.center,
              decoration: AppDecorations.gradeBadgeRounded(gradeColor),
              child: Text(
                gradeName,
                style: const TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subjectName,
                    style: textTheme.titleMedium,
                  ),
                  Text(
                    '${attempt.credits.toStringAsFixed(0)} Credits',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),

            IconButton(
              icon: const Icon(Icons.edit_outlined),
              color: c.textSecondary,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (context) => AddSubject(
                      initialSemesterId: semester.id,
                      attemptToEdit: attempt,
                    ),
                  ),
                );
              },
            ),

            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: c.textSecondary,
              onPressed: () async {
                await deleteSubjectAttempt(ref, attempt);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteSemesterDialog(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Semester?'),
          content: Text(
            'Are you sure you want to delete "${semester.name}"? This will permanently remove this semester and all its subject entries.',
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
                  await deleteSemester(ref, semester.id);
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    AppNotifications.success(
                      message: 'Semester deleted successfully.',
                    );
                  }
                } catch (_) {
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  AppNotifications.error(
                    title: 'Delete Failed',
                    message: 'Unable to delete semester. Please try again.',
                  );
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
