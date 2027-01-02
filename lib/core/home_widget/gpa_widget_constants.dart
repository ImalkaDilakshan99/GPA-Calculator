/// Shared preference keys and widget provider names used to synchronize
/// academic data between the Flutter app and the Android home screen widgets.
abstract final class GpaWidgetConstants {
  // ── Data keys (must match the Kotlin widget renderer) ───────────────
  static const String keyCgpa = 'cgpa';
  static const String keyLatestSemesterGpa = 'latest_semester_gpa';
  static const String keyLatestSemesterName = 'latest_semester_name';
  static const String keyCompletedSemesterCount = 'completed_semester_count';
  static const String keySemesterHistory = 'semester_history';
  static const String keyMotivationalMessage = 'motivational_message';
  static const String keyAccentColor = 'accent_color';
  static const String keyAccentLightColor = 'accent_light_color';
  static const String keyAccentDarkColor = 'accent_dark_color';
  static const String keyAppearanceMode = 'appearance_mode';
  static const String keyHasSemesters = 'has_semesters';
  static const String keyHasRecords = 'has_records';
  static const String keyHasCompletedSemester = 'has_completed_semester';
  static const String keyMaxGpa = 'max_gpa';
  static const String keyMinGpa = 'min_gpa';
  static const String keyIsHigherBetter = 'is_higher_better';
  static const String keyDecimalPlaces = 'decimal_places';
  static const String keyUpdatedAt = 'updated_at';

  // ── Android widget provider class names ─────────────────────────────
  static const String smallProvider = 'GpaSmallWidgetProvider';
  static const String mediumProvider = 'GpaMediumWidgetProvider';
  static const String largeProvider = 'GpaLargeWidgetProvider';

  static const String androidPackage = 'com.example.gpa_calculator';

  static const List<String> allProviders = [
    smallProvider,
    mediumProvider,
    largeProvider,
  ];
}
