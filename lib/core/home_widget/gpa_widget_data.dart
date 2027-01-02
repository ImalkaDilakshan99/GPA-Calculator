import 'dart:convert';

/// Single semester GPA entry shown in the widget history / chart.
class GpaWidgetSemesterEntry {
  const GpaWidgetSemesterEntry({
    required this.name,
    required this.gpa,
    required this.academicYear,
    required this.semesterNumber,
  });

  final String name;
  final double gpa;
  final int academicYear;
  final int semesterNumber;

  Map<String, Object?> toJson() => {
        'name': name,
        'gpa': gpa,
        'academicYear': academicYear,
        'semesterNumber': semesterNumber,
      };
}

/// Immutable snapshot of everything the Android home screen widgets display.
class GpaWidgetData {
  const GpaWidgetData({
    required this.hasSemesters,
    required this.hasRecords,
    required this.hasCompletedSemester,
    required this.cgpaText,
    required this.latestSemesterGpaText,
    required this.latestSemesterName,
    required this.completedSemesterCount,
    required this.semesterHistory,
    required this.motivationalMessage,
    required this.accentColorHex,
    required this.accentLightColorHex,
    required this.accentDarkColorHex,
    required this.appearanceMode,
    required this.maxGpa,
    required this.minGpa,
    required this.isHigherBetter,
    required this.decimalPlaces,
    required this.updatedAt,
  });

  final bool hasSemesters;
  final bool hasRecords;
  final bool hasCompletedSemester;
  final String cgpaText;
  final String latestSemesterGpaText;
  final String latestSemesterName;
  final int completedSemesterCount;
  final List<GpaWidgetSemesterEntry> semesterHistory;
  final String motivationalMessage;

  /// Resolved accent color in `#RRGGBB` format for the active appearance.
  final String accentColorHex;

  /// Light-mode and dark-mode accent colors so the native widget can pick the
  /// right shade when following the system appearance.
  final String accentLightColorHex;
  final String accentDarkColorHex;

  /// One of `light`, `dark`, or `system`.
  final String appearanceMode;
  final double maxGpa;
  final double minGpa;
  final bool isHigherBetter;
  final int decimalPlaces;
  final String updatedAt;

  String get semesterHistoryJson =>
      jsonEncode(semesterHistory.map((e) => e.toJson()).toList());

  Map<String, Object?> toPreferences() => {
        'has_semesters': hasSemesters,
        'has_records': hasRecords,
        'has_completed_semester': hasCompletedSemester,
        'cgpa': cgpaText,
        'latest_semester_gpa': latestSemesterGpaText,
        'latest_semester_name': latestSemesterName,
        'completed_semester_count': completedSemesterCount,
        'semester_history': semesterHistoryJson,
        'motivational_message': motivationalMessage,
        'accent_color': accentColorHex,
        'accent_light_color': accentLightColorHex,
        'accent_dark_color': accentDarkColorHex,
        'appearance_mode': appearanceMode,
        'max_gpa': maxGpa.toString(),
        'min_gpa': minGpa.toString(),
        'is_higher_better': isHigherBetter,
        'decimal_places': decimalPlaces,
        'updated_at': updatedAt,
      };
}
