import 'dart:ui';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:gpa_calculator/core/home_widget/gpa_widget_constants.dart';
import 'package:gpa_calculator/core/home_widget/gpa_widget_data.dart';
import 'package:gpa_calculator/core/services/gpa_calculator_service.dart';
import 'package:gpa_calculator/domain/entities/grading_scale_entity.dart';
import 'package:gpa_calculator/domain/entities/semester_entity.dart';
import 'package:gpa_calculator/viewModels/theme_view_model.dart';
import 'package:home_widget/home_widget.dart';

/// Prepares academic progress data and synchronizes it with the Android
/// home screen widgets through the [home_widget] shared preferences bridge.
class GpaWidgetService {
  const GpaWidgetService();

  /// Builds the widget snapshot using the existing [GpaCalculatorService]
  /// rules. No GPA logic is duplicated here.
  GpaWidgetData buildData({
    required List<SemesterEntity> semesters,
    GradingScaleEntity? scale,
    required GpaCalculatorService calculator,
    required ThemeSettingsState themeSettings,
    Brightness? platformBrightness,
  }) {
    final busySemesters =
        semesters.where((s) => s.subjects.isNotEmpty).toList();
    final hasSemesters = semesters.isNotEmpty;
    final hasRecords = busySemesters.isNotEmpty;

    final places = scale?.decimalPlaces ?? 2;
    final maxGpa = scale?.maximumGpa ?? 4.0;
    final minGpa = scale?.minimumValue ?? 0.0;
    final isHigherBetter = scale?.isHigherBetter ?? true;

    // Sort chronologically so the latest completed semester is last.
    final sorted = List<SemesterEntity>.from(semesters)
      ..sort((a, b) {
        final yearCmp = a.academicYear.compareTo(b.academicYear);
        if (yearCmp != 0) return yearCmp;
        final semCmp = a.semesterNumber.compareTo(b.semesterNumber);
        if (semCmp != 0) return semCmp;
        return a.id.compareTo(b.id);
      });

    final history = <GpaWidgetSemesterEntry>[];
    SemesterEntity? latestCompletedSemester;
    double latestCompletedGpa = 0.0;

    for (final semester in sorted) {
      final result = calculator.calculateSemesterGpa(
        semester.subjects,
        scale: scale,
      );
      // A semester counts as completed only when it has graded credit work.
      if (result.totalCredits <= 0) continue;

      history.add(
        GpaWidgetSemesterEntry(
          name: semester.name,
          gpa: result.gpa,
          academicYear: semester.academicYear,
          semesterNumber: semester.semesterNumber,
        ),
      );
      latestCompletedSemester = semester;
      latestCompletedGpa = result.gpa;
    }

    final cumulative = calculator.calculateCumulativeGpa(
      sorted,
      scale: scale,
    );
    final hasCompletedSemester = cumulative.totalCredits > 0 && history.isNotEmpty;

    final cgpaText = hasCompletedSemester
        ? cumulative.gpa.toStringAsFixed(places)
        : '--';
    final latestGpaText = latestCompletedSemester != null
        ? latestCompletedGpa.toStringAsFixed(places)
        : '--';

    final brightness = platformBrightness ?? PlatformDispatcher.instance.platformBrightness;
    final resolvedBrightness = switch (themeSettings.themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => brightness,
    };

    String toHex(Color color) =>
        '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

    final accentColor =
        themeSettings.accentPalette.accentFor(resolvedBrightness);
    final accentHex = toHex(accentColor);

    return GpaWidgetData(
      hasSemesters: hasSemesters,
      hasRecords: hasRecords,
      hasCompletedSemester: hasCompletedSemester,
      cgpaText: cgpaText,
      latestSemesterGpaText: latestGpaText,
      latestSemesterName: latestCompletedSemester?.name ?? '',
      completedSemesterCount: history.length,
      semesterHistory: history,
      motivationalMessage: _motivationalMessage(
        hasSemesters: hasSemesters,
        hasRecords: hasRecords,
        hasCompletedSemester: hasCompletedSemester,
        cgpa: cumulative.gpa,
        maxGpa: maxGpa,
        isHigherBetter: isHigherBetter,
        minGpa: minGpa,
      ),
      accentColorHex: accentHex,
      accentLightColorHex:
          toHex(themeSettings.accentPalette.lightAccent),
      accentDarkColorHex: toHex(themeSettings.accentPalette.darkAccent),
      appearanceMode: switch (themeSettings.themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
      maxGpa: maxGpa,
      minGpa: minGpa,
      isHigherBetter: isHigherBetter,
      decimalPlaces: places,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  String _motivationalMessage({
    required bool hasSemesters,
    required bool hasRecords,
    required bool hasCompletedSemester,
    required double cgpa,
    required double maxGpa,
    required double minGpa,
    required bool isHigherBetter,
  }) {
    if (!hasSemesters) {
      return 'Add your first semester to start tracking your GPA.';
    }
    if (!hasRecords) {
      return 'Add subjects to your semester to get started.';
    }
    if (!hasCompletedSemester) {
      return 'Add grades to your subjects to see your GPA.';
    }

    final range = (maxGpa - minGpa).abs();
    double score;
    if (range == 0) {
      score = 1.0;
    } else if (isHigherBetter) {
      score = ((cgpa - minGpa) / range).clamp(0.0, 1.0);
    } else {
      score = ((maxGpa - cgpa) / range).clamp(0.0, 1.0);
    }

    if (score >= 0.9) return 'Outstanding work! Keep it up.';
    if (score >= 0.75) return "Great progress — you're doing well!";
    if (score >= 0.6) return 'Good effort — keep pushing forward.';
    return 'Every semester is a new chance to improve.';
  }

  /// Saves the snapshot and asks Android to refresh all GPA widgets.
  Future<void> sync({
    required List<SemesterEntity> semesters,
    GradingScaleEntity? scale,
    required GpaCalculatorService calculator,
    required ThemeSettingsState themeSettings,
    Brightness? platformBrightness,
  }) async {
    final data = buildData(
      semesters: semesters,
      scale: scale,
      calculator: calculator,
      themeSettings: themeSettings,
      platformBrightness: platformBrightness,
    );
    await saveData(data);
  }

  Future<void> saveData(GpaWidgetData data) async {
    final prefs = data.toPreferences();
    for (final entry in prefs.entries) {
      await HomeWidget.saveWidgetData(entry.key, entry.value);
    }
    await requestWidgetUpdate();
  }

  /// Clears stale widget values (e.g. after data reset).
  Future<void> clear() async {
    await HomeWidget.saveWidgetData<String>(GpaWidgetConstants.keyCgpa, '--');
    await HomeWidget.saveWidgetData<String>(
      GpaWidgetConstants.keyLatestSemesterGpa,
      '--',
    );
    await HomeWidget.saveWidgetData<int>(
      GpaWidgetConstants.keyCompletedSemesterCount,
      0,
    );
    await HomeWidget.saveWidgetData<String>(
      GpaWidgetConstants.keySemesterHistory,
      '[]',
    );
    await HomeWidget.saveWidgetData<bool>(
      GpaWidgetConstants.keyHasSemesters,
      false,
    );
    await HomeWidget.saveWidgetData<bool>(
      GpaWidgetConstants.keyHasRecords,
      false,
    );
    await HomeWidget.saveWidgetData<bool>(
      GpaWidgetConstants.keyHasCompletedSemester,
      false,
    );
    await HomeWidget.saveWidgetData<String>(
      GpaWidgetConstants.keyMotivationalMessage,
      'Add your first semester to start tracking your GPA.',
    );
    await requestWidgetUpdate();
  }

  /// Requests an update for the small, medium, and large widget providers.
  Future<void> requestWidgetUpdate() async {
    for (final provider in GpaWidgetConstants.allProviders) {
      try {
        await HomeWidget.updateWidget(
          qualifiedAndroidName:
              '${GpaWidgetConstants.androidPackage}.widget.$provider',
        );
      } catch (_) {
        // Widget may not be supported on this platform; ignore safely.
      }
    }
  }
}
