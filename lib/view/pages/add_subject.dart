import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/notifications/app_notifications.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:gpa_calculator/domain/entities/semester_entity.dart';
import 'package:gpa_calculator/domain/entities/semester_subject_entity.dart';
import 'package:gpa_calculator/models/grade_model.dart';
import 'package:gpa_calculator/viewModels/dashboard_view_model.dart';

class AddSubject extends ConsumerStatefulWidget {
  final int? initialSemesterId;
  final SemesterSubjectEntity? attemptToEdit;

  const AddSubject({
    super.key,
    this.initialSemesterId,
    this.attemptToEdit,
  });

  bool get isEditing => attemptToEdit != null;

  @override
  ConsumerState<AddSubject> createState() => _AddSubjectState();
}

class _AddSubjectState extends ConsumerState<AddSubject> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  int credits = 0;
  static const int _maxCredits = 12;

  GradeModel? selectedGrade;
  SemesterEntity? selectedSemester;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final editAttempt = widget.attemptToEdit;
    _nameController = TextEditingController(
      text: editAttempt?.subject?.subjectName ?? '',
    );
    credits = editAttempt != null ? editAttempt.credits.toInt() : 0;
    if (editAttempt != null && editAttempt.grade != null) {
      final match = gradeDefinitions.where(
        (g) => g.grade.trim().toUpperCase() == editAttempt.grade!.trim().toUpperCase(),
      );
      if (match.isNotEmpty) {
        selectedGrade = match.first;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    final semestersAsync = ref.watch(semestersStreamProvider);
    final availableGrades = ref.watch(activeGradeDefinitionsProvider);

    // Match initial edit attempt grade against active grading scale definitions
    if (selectedGrade == null && widget.attemptToEdit?.grade != null && availableGrades.isNotEmpty) {
      final editGrade = widget.attemptToEdit!.grade!.trim().toUpperCase();
      final match = availableGrades.where(
        (g) => g.grade.trim().toUpperCase() == editGrade,
      );
      if (match.isNotEmpty) {
        selectedGrade = match.first;
      }
    }

    // Pre-select semester when semesters load and we have an initial ID
    final targetSemesterId = widget.attemptToEdit?.semesterId ?? widget.initialSemesterId;
    semestersAsync.whenData((semesters) {
      if (selectedSemester == null && targetSemesterId != null) {
        final match = semesters.where((s) => s.id == targetSemesterId);
        if (match.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && selectedSemester == null) {
              setState(() => selectedSemester = match.first);
            }
          });
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Subject' : 'Add Subject',
          style: textTheme.headlineSmall,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      body: SingleChildScrollView(
        child: Column(
          children: [
            _heroBox(context),

            const SizedBox(height: AppDimensions.md),

            Padding(
              padding: AppDimensions.paddingHorizontalLg,
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Fields for subject name
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'Subject Name',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a subject name';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: AppDimensions.md),

                    // Fields for credits
                    Container(
                      decoration: AppDecorations.counterBoxOf(context),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.sm,
                        vertical: AppDimensions.xs,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            iconSize: AppDimensions.iconXl,
                            icon: const Icon(Icons.remove),
                            style: IconButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                            ),
                            onPressed: () {
                              setState(() {
                                if (credits > 0) {
                                  credits--;
                                }
                              });
                            },
                          ),

                          Column(
                            children: [
                              Text(
                                credits.toString(),
                                style: textTheme.displayLarge,
                              ),
                              Text(
                                'Credits',
                                style: textTheme.labelMedium,
                              ),
                            ],
                          ),

                          IconButton(
                            iconSize: AppDimensions.iconXl,
                            icon: const Icon(Icons.add),
                            style: IconButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                            ),
                            onPressed: () {
                              setState(() {
                                if (credits < _maxCredits) {
                                  credits++;
                                }
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppDimensions.lg),

                    // Fields for grade selection
                    Row(
                      children: [
                        Text(
                          'Grade Obtained',
                          style: textTheme.titleMedium,
                        ),
                      ],
                    ),

                    const SizedBox(height: AppDimensions.sm),

                    DropdownButtonFormField<GradeModel>(
                      key: ValueKey(selectedGrade?.grade),
                      initialValue: selectedGrade,
                      dropdownColor: c.surfaceVariant,
                      hint: const Text('Select Grade'),
                      items: availableGrades.map((grade) {
                        return DropdownMenuItem<GradeModel>(
                          value: grade,
                          child: Row(
                            children: [
                              // The Colored Circle
                              Container(
                                width: AppDimensions.gradeBadgeSize,
                                height: AppDimensions.gradeBadgeSize,
                                decoration: AppDecorations.gradeBadge(
                                  Color(grade.colorValue),
                                ),
                                child: Center(
                                  child: Text(
                                    grade.grade,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppDimensions.md),
                              Text(
                                grade.gradePoint.toStringAsFixed(2),
                                style: textTheme.bodyMedium?.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a grade';
                        }
                        return null;
                      },
                      onChanged: (GradeModel? newValue) {
                        setState(() {
                          selectedGrade = newValue;
                        });
                      },
                    ),

                    const SizedBox(height: AppDimensions.xs),

                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Select the final grade awarded for this subject.',
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),

                    // Select the semester
                    const SizedBox(height: AppDimensions.lg),

                    semestersAsync.when(
                      data: (semesters) {
                        return DropdownButtonFormField<SemesterEntity>(
                          key: ValueKey(selectedSemester?.id),
                          initialValue: selectedSemester,
                          dropdownColor: c.surfaceVariant,
                          hint: const Text('Select Semester'),
                          items: semesters.map((semester) {
                            return DropdownMenuItem<SemesterEntity>(
                              value: semester,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    color: colorScheme.primary,
                                    size: AppDimensions.iconSm,
                                  ),
                                  const SizedBox(width: AppDimensions.md),
                                  Text(
                                    '${semester.name} (${semester.academicYear})',
                                    style: textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a semester';
                            }
                            return null;
                          },
                          onChanged: (SemesterEntity? newValue) {
                            setState(() {
                              selectedSemester = newValue;
                            });
                          },
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Text('Error loading semesters: $err'),
                    ),

                    const SizedBox(height: AppDimensions.xxxl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: AppDimensions.paddingHorizontalLg,
        child: SizedBox(
          width: double.infinity,
          child: FloatingActionButton.extended(
            onPressed: _isSaving ? null : _saveSubject,
            label: _isSaving
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.onPrimary,
                    ),
                  )
                : Text(
                    widget.isEditing ? 'Update Subject' : 'Save Subject',
                    style: AppTextStyles.buttonSmall.copyWith(
                      color: colorScheme.onPrimary,
                    ),
                  ),
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            icon: _isSaving
                ? null
                : Icon(widget.isEditing ? Icons.save_outlined : Icons.check),
          ),
        ),
      ),
    );
  }

  Future<void> _saveSubject() async {
    if (!_formKey.currentState!.validate()) return;

    if (credits <= 0) {
      AppNotifications.warning(
        title: 'Invalid Credits',
        message: 'Credits must be greater than 0.',
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (widget.isEditing) {
        await updateSubjectInSemester(
          ref,
          attempt: widget.attemptToEdit!,
          subjectName: _nameController.text.trim(),
          credits: credits.toDouble(),
          grade: selectedGrade!.grade,
          gradePoint: selectedGrade!.gradePoint,
          semesterId: selectedSemester?.id,
        );

        if (mounted) {
          Navigator.of(context).pop();
          AppNotifications.success(
            message: 'Subject updated successfully.',
          );
        }
      } else {
        await addSubjectToSemester(
          ref,
          subjectName: _nameController.text.trim(),
          semesterId: selectedSemester!.id,
          credits: credits.toDouble(),
          grade: selectedGrade!.grade,
          gradePoint: selectedGrade!.gradePoint,
        );

        if (mounted) {
          Navigator.of(context).pop();
          AppNotifications.success(
            message: 'Subject added successfully.',
          );
        }
      }
    } catch (_) {
      if (mounted) {
        AppNotifications.error(
          title: 'Save Failed',
          message: 'Unable to save subject. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _heroBox(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Padding(
      padding: AppDimensions.paddingHorizontalLg,
      child: Container(
        height: AppDimensions.heroCardHeight,
        width: double.infinity,
        decoration: AppDecorations.heroCardOf(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.isEditing ? Icons.edit_note : Icons.school,
              color: colorScheme.onPrimary,
              size: AppDimensions.iconLg,
            ),
            const SizedBox(height: AppDimensions.sm),
            Text(
              widget.isEditing ? 'EDIT COURSE ENTRY' : 'NEW COURSE ENTRY',
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
