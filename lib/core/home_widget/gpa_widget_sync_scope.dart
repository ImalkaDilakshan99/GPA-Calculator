import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/database/database_providers.dart';
import 'package:gpa_calculator/core/home_widget/gpa_widget_service.dart';
import 'package:gpa_calculator/domain/entities/grading_scale_entity.dart';
import 'package:gpa_calculator/domain/entities/semester_entity.dart';
import 'package:gpa_calculator/viewModels/dashboard_view_model.dart';
import 'package:gpa_calculator/viewModels/theme_view_model.dart';

final gpaWidgetServiceProvider = Provider<GpaWidgetService>(
  (ref) => const GpaWidgetService(),
);

/// Watches academic data and theme changes while the app is alive and keeps
/// the Android home screen widgets synchronized with the latest real values.
///
/// Updates only fire after the Drift streams emit successfully, so widget
/// data is never written for failed database operations.
class GpaWidgetSyncScope extends ConsumerStatefulWidget {
  final Widget child;

  const GpaWidgetSyncScope({super.key, required this.child});

  @override
  ConsumerState<GpaWidgetSyncScope> createState() =>
      _GpaWidgetSyncScopeState();
}

class _GpaWidgetSyncScopeState extends ConsumerState<GpaWidgetSyncScope>
    with WidgetsBindingObserver {
  Timer? _debounce;
  bool _syncing = false;
  bool _syncAgain = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) _scheduleSync();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleSync();
    }
  }

  @override
  void didChangePlatformBrightness() {
    // Keeps widget accent colors aligned with the active light/dark mode
    // when the app follows the system appearance.
    _scheduleSync();
  }

  void _scheduleSync() {
    if (_disposed) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _sync);
  }

  Future<void> _sync() async {
    if (_disposed) return;
    if (_syncing) {
      _syncAgain = true;
      return;
    }
    _syncing = true;
    try {
      final semesterRepository = ref.read(semesterRepositoryProvider);
      final studentRepository = ref.read(studentRepositoryProvider);
      final gradingScaleRepository = ref.read(gradingScaleRepositoryProvider);
      final calculator = ref.read(gpaCalculatorServiceProvider);
      final themeSettings = ref.read(themeSettingsProvider);

      final semesters = await semesterRepository.getAllSemesters();
      GradingScaleEntity? scale;
      final profile = await studentRepository.getProfile();
      scale = profile?.gradingScale;
      scale ??= await gradingScaleRepository.getDefaultScale();

      if (_disposed) return;
      await ref.read(gpaWidgetServiceProvider).sync(
            semesters: semesters,
            scale: scale,
            calculator: calculator,
            themeSettings: themeSettings,
            platformBrightness:
                WidgetsBinding.instance.platformDispatcher.platformBrightness,
          );
    } catch (_) {
      // Never interrupt the app if widget synchronization fails.
    } finally {
      _syncing = false;
      if (_syncAgain && !_disposed) {
        _syncAgain = false;
        _scheduleSync();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<SemesterEntity>>>(
      semestersStreamProvider,
      (_, next) {
        // Skip error emissions so failed database operations never publish
        // stale or partial values to the widget.
        if (next.hasValue) _scheduleSync();
      },
    );
    ref.listen<ThemeSettingsState>(
      themeSettingsProvider,
      (_, _) => _scheduleSync(),
    );
    ref.listen(
      activeGradingScaleProvider,
      (_, _) => _scheduleSync(),
    );
    return widget.child;
  }
}
