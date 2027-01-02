import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/home_widget/gpa_widget_sync_scope.dart';
import 'package:gpa_calculator/core/services/theme_preferences_service.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:gpa_calculator/view/pages/main_screen.dart';
import 'package:gpa_calculator/viewModels/theme_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final themePrefsService = ThemePreferencesService(prefs);

  runApp(
    ProviderScope(
      overrides: [
        themePreferencesServiceProvider.overrideWithValue(themePrefsService),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeSettings = ref.watch(themeSettingsProvider);

    return ToastificationWrapper(
      config: ToastificationConfig(
        alignment: Alignment.topCenter,
        itemWidth: 420,
        maxToastLimit: 1,
        maxTitleLines: 2,
        maxDescriptionLines: 4,
        marginBuilder: (context, alignment) =>
            const EdgeInsets.only(top: 8),
      ),
      child: MaterialApp(
        title: 'GPA Calculator',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.buildLightTheme(themeSettings.accentPalette),
        darkTheme: AppTheme.buildDarkTheme(themeSettings.accentPalette),
        themeMode: themeSettings.themeMode,
        themeAnimationDuration: const Duration(milliseconds: 280),
        themeAnimationCurve: Curves.easeInOutCubic,
        home: const GpaWidgetSyncScope(child: MainScreen()),
      ),
    );
  }
}
