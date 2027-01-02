import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gpa_calculator/core/services/theme_preferences_service.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:gpa_calculator/viewModels/theme_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AccentPalette', () {
    test('defines expected seed colors and stable storage keys', () {
      expect(AccentPalette.blue.seedColor, const Color(0xFF3B82F6));
      expect(AccentPalette.purple.seedColor, const Color(0xFF8B5CF6));
      expect(AccentPalette.green.seedColor, const Color(0xFF10B981));
      expect(AccentPalette.pink.seedColor, const Color(0xFFEC4899));

      expect(AccentPalette.fromStorageKey('blue'), AccentPalette.blue);
      expect(AccentPalette.fromStorageKey('purple'), AccentPalette.purple);
      expect(AccentPalette.fromStorageKey('green'), AccentPalette.green);
      expect(AccentPalette.fromStorageKey('pink'), AccentPalette.pink);
      expect(AccentPalette.fromStorageKey('unknown'), AccentPalette.blue);
      expect(AccentPalette.fromStorageKey(null), AccentPalette.blue);
    });
  });

  group('AppTheme', () {
    test('builds all 8 light/dark and accent combinations cleanly', () {
      for (final palette in AccentPalette.values) {
        final light = AppTheme.buildLightTheme(palette);
        final dark = AppTheme.buildDarkTheme(palette);

        expect(light.brightness, Brightness.light);
        expect(light.useMaterial3, isTrue);
        expect(light.colorScheme.primary, palette.lightAccent);
        expect(light.extension<AppSurfaceColors>(), isNotNull);

        expect(dark.brightness, Brightness.dark);
        expect(dark.useMaterial3, isTrue);
        expect(dark.colorScheme.primary, palette.seedColor);
        expect(dark.extension<AppSurfaceColors>(), isNotNull);
      }
    });
  });

  group('ThemePreferencesService', () {
    test('returns Dark and Blue defaults when storage is empty or invalid',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = ThemePreferencesService(prefs);

      expect(service.readThemeModeSync(), ThemeMode.dark);
      expect(service.readAccentPaletteSync(), AccentPalette.blue);
      expect(await service.loadThemeMode(), ThemeMode.dark);
      expect(await service.loadAccentPalette(), AccentPalette.blue);

      await prefs.setString(ThemePreferencesService.themeModeKey, 'invalid');
      await prefs.setString(
        ThemePreferencesService.accentPaletteKey,
        'nonexistent',
      );
      expect(service.readThemeModeSync(), ThemeMode.dark);
      expect(service.readAccentPaletteSync(), AccentPalette.blue);
    });

    test('persists and restores all modes and palettes', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = ThemePreferencesService(prefs);

      for (final mode in ThemeMode.values) {
        await service.saveThemeMode(mode);
        expect(await service.loadThemeMode(), mode);
      }

      for (final palette in AccentPalette.values) {
        await service.saveAccentPalette(palette);
        expect(await service.loadAccentPalette(), palette);
      }
    });
  });

  group('ThemeSettingsNotifier', () {
    test('reactively updates state and persists changes', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = ThemePreferencesService(prefs);

      final container = ProviderContainer(
        overrides: [
          themePreferencesServiceProvider.overrideWithValue(service),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(themeSettingsProvider).themeMode, ThemeMode.dark);
      expect(
        container.read(themeSettingsProvider).accentPalette,
        AccentPalette.blue,
      );

      final notifier = container.read(themeSettingsProvider.notifier);
      await notifier.setThemeMode(ThemeMode.light);
      await notifier.setAccentPalette(AccentPalette.purple);

      final updated = container.read(themeSettingsProvider);
      expect(updated.themeMode, ThemeMode.light);
      expect(updated.accentPalette, AccentPalette.purple);

      // Verify persistence in a fresh container (simulating app restart)
      final restartedContainer = ProviderContainer(
        overrides: [
          themePreferencesServiceProvider.overrideWithValue(
            ThemePreferencesService(prefs),
          ),
        ],
      );
      addTearDown(restartedContainer.dispose);

      final restored = restartedContainer.read(themeSettingsProvider);
      expect(restored.themeMode, ThemeMode.light);
      expect(restored.accentPalette, AccentPalette.purple);
    });
  });
}
