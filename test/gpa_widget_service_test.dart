import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gpa_calculator/core/home_widget/gpa_widget_service.dart';
import 'package:gpa_calculator/core/services/gpa_calculator_service.dart';
import 'package:gpa_calculator/core/theme/accent_palette.dart';
import 'package:gpa_calculator/domain/entities/semester_entity.dart';
import 'package:gpa_calculator/domain/entities/semester_subject_entity.dart';
import 'package:gpa_calculator/viewModels/theme_view_model.dart';

void main() {
  const widgetService = GpaWidgetService();
  const calculator = GpaCalculatorService();
  final now = DateTime(2026, 1, 1);

  SemesterSubjectEntity graded({
    required int id,
    required int semesterId,
    required double credits,
    required String grade,
    required double gradePoint,
  }) {
    return SemesterSubjectEntity(
      id: id,
      semesterId: semesterId,
      subjectId: id,
      credits: credits,
      grade: grade,
      gradePoint: gradePoint,
      createdAt: now,
      updatedAt: now,
    );
  }

  SemesterSubjectEntity ungraded({
    required int id,
    required int semesterId,
    required double credits,
  }) {
    return SemesterSubjectEntity(
      id: id,
      semesterId: semesterId,
      subjectId: id,
      credits: credits,
      createdAt: now,
      updatedAt: now,
    );
  }

  SemesterEntity semester({
    required int id,
    required String name,
    required int year,
    required int number,
    List<SemesterSubjectEntity> subjects = const [],
  }) {
    return SemesterEntity(
      id: id,
      name: name,
      academicYear: year,
      semesterNumber: number,
      subjects: subjects,
      createdAt: now,
      updatedAt: now,
    );
  }

  const darkBlueTheme = ThemeSettingsState(
    themeMode: ThemeMode.dark,
    accentPalette: AccentPalette.blue,
  );

  group('GpaWidgetService.buildData', () {
    test('builds onboarding snapshot when there are no semesters', () {
      final data = widgetService.buildData(
        semesters: const [],
        calculator: calculator,
        themeSettings: darkBlueTheme,
        platformBrightness: Brightness.dark,
      );

      expect(data.hasSemesters, isFalse);
      expect(data.hasRecords, isFalse);
      expect(data.hasCompletedSemester, isFalse);
      expect(data.cgpaText, '--');
      expect(data.latestSemesterGpaText, '--');
      expect(data.completedSemesterCount, 0);
      expect(data.semesterHistory, isEmpty);
      expect(
        data.motivationalMessage,
        'Add your first semester to start tracking your GPA.',
      );
      expect(data.accentColorHex, '#60A5FA');
      expect(data.accentLightColorHex, '#2563EB');
      expect(data.accentDarkColorHex, '#60A5FA');
      expect(data.appearanceMode, 'dark');
    });

    test('distinguishes empty semester and ungraded subjects from completed work',
        () {
      final emptySemester = semester(
        id: 1,
        name: 'Fall 2025',
        year: 2025,
        number: 1,
      );
      final emptyData = widgetService.buildData(
        semesters: [emptySemester],
        calculator: calculator,
        themeSettings: darkBlueTheme,
      );
      expect(emptyData.hasSemesters, isTrue);
      expect(emptyData.hasRecords, isFalse);
      expect(emptyData.hasCompletedSemester, isFalse);
      expect(emptyData.cgpaText, '--');
      expect(emptyData.completedSemesterCount, 0);
      expect(
        emptyData.motivationalMessage,
        'Add subjects to your semester to get started.',
      );

      final ungradedSemester = semester(
        id: 2,
        name: 'Spring 2026',
        year: 2026,
        number: 1,
        subjects: [ungraded(id: 10, semesterId: 2, credits: 3)],
      );
      final ungradedData = widgetService.buildData(
        semesters: [ungradedSemester],
        calculator: calculator,
        themeSettings: darkBlueTheme,
      );
      expect(ungradedData.hasSemesters, isTrue);
      expect(ungradedData.hasRecords, isTrue);
      expect(ungradedData.hasCompletedSemester, isFalse);
      expect(ungradedData.cgpaText, '--');
      expect(ungradedData.latestSemesterGpaText, '--');
      expect(ungradedData.completedSemesterCount, 0);
      expect(ungradedData.semesterHistory, isEmpty);
      expect(
        ungradedData.motivationalMessage,
        'Add grades to your subjects to see your GPA.',
      );
    });

    test('uses existing calculator rules and sorts history chronologically',
        () {
      final fall = semester(
        id: 1,
        name: 'Fall 2025',
        year: 2025,
        number: 1,
        subjects: [
          graded(
            id: 1,
            semesterId: 1,
            credits: 3,
            grade: 'A',
            gradePoint: 4.0,
          ),
          graded(
            id: 2,
            semesterId: 1,
            credits: 3,
            grade: 'B',
            gradePoint: 3.0,
          ),
        ],
      );
      final spring = semester(
        id: 2,
        name: 'Spring 2026',
        year: 2026,
        number: 1,
        subjects: [
          graded(
            id: 3,
            semesterId: 2,
            credits: 3,
            grade: 'A',
            gradePoint: 4.0,
          ),
          graded(
            id: 4,
            semesterId: 2,
            credits: 1,
            grade: 'B',
            gradePoint: 3.0,
          ),
          ungraded(id: 5, semesterId: 2, credits: 4),
        ],
      );

      final data = widgetService.buildData(
        // Deliberately unsorted input.
        semesters: [spring, fall],
        calculator: calculator,
        themeSettings: darkBlueTheme,
      );

      // Fall: 3.5, Spring: 3.75, CGPA: (21 + 15) / 10 = 3.60.
      expect(data.hasCompletedSemester, isTrue);
      expect(data.completedSemesterCount, 2);
      expect(data.cgpaText, '3.60');
      expect(data.latestSemesterGpaText, '3.75');
      expect(data.latestSemesterName, 'Spring 2026');
      expect(data.semesterHistory.map((e) => e.name), [
        'Fall 2025',
        'Spring 2026',
      ]);
      expect(data.semesterHistory.map((e) => e.gpa), [3.5, 3.75]);
      expect(
        data.motivationalMessage,
        'Outstanding work! Keep it up.',
      );
    });

    test('does not count semesters without graded credits as latest', () {
      final completed = semester(
        id: 1,
        name: 'Year 1 Sem 1',
        year: 2025,
        number: 1,
        subjects: [
          graded(
            id: 1,
            semesterId: 1,
            credits: 3,
            grade: 'B',
            gradePoint: 3.0,
          ),
        ],
      );
      final futureEmpty = semester(
        id: 2,
        name: 'Year 1 Sem 2',
        year: 2025,
        number: 2,
        subjects: [ungraded(id: 2, semesterId: 2, credits: 3)],
      );

      final data = widgetService.buildData(
        semesters: [futureEmpty, completed],
        calculator: calculator,
        themeSettings: darkBlueTheme,
      );

      expect(data.completedSemesterCount, 1);
      expect(data.latestSemesterGpaText, '3.00');
      expect(data.latestSemesterName, 'Year 1 Sem 1');
      expect(data.cgpaText, '3.00');
      expect(data.semesterHistory, hasLength(1));
    });

    test('resolves system appearance accent for current brightness', () {
      const systemTheme = ThemeSettingsState(
        themeMode: ThemeMode.system,
        accentPalette: AccentPalette.green,
      );

      final light = widgetService.buildData(
        semesters: const [],
        calculator: calculator,
        themeSettings: systemTheme,
        platformBrightness: Brightness.light,
      );
      final dark = widgetService.buildData(
        semesters: const [],
        calculator: calculator,
        themeSettings: systemTheme,
        platformBrightness: Brightness.dark,
      );

      expect(light.appearanceMode, 'system');
      expect(light.accentColorHex, '#059669');
      expect(dark.accentColorHex, '#34D399');
      // Both shades are always published for the native widget.
      expect(light.accentLightColorHex, '#059669');
      expect(light.accentDarkColorHex, '#34D399');
    });
  });

  group('GpaWidgetData.toPreferences', () {
    test('publishes keys expected by the native widget renderer', () {
      final data = widgetService.buildData(
        semesters: const [],
        calculator: calculator,
        themeSettings: darkBlueTheme,
      );
      final prefs = data.toPreferences();

      expect(
        prefs.keys,
        containsAll([
          'has_semesters',
          'has_records',
          'has_completed_semester',
          'cgpa',
          'latest_semester_gpa',
          'latest_semester_name',
          'completed_semester_count',
          'semester_history',
          'motivational_message',
          'accent_color',
          'accent_light_color',
          'accent_dark_color',
          'appearance_mode',
          'max_gpa',
          'min_gpa',
          'is_higher_better',
          'decimal_places',
          'updated_at',
        ]),
      );
      expect(prefs['has_semesters'], false);
      expect(prefs['semester_history'], '[]');
      expect(prefs['max_gpa'], '4.0');
      expect(prefs['min_gpa'], '0.0');
      expect(prefs['is_higher_better'], true);
      expect(prefs['decimal_places'], 2);
    });
  });
}
