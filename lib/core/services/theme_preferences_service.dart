import 'package:flutter/material.dart';
import 'package:gpa_calculator/core/theme/accent_palette.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists lightweight UI appearance preferences using [SharedPreferences].
///
/// Uses stable string keys instead of display labels so renaming UI options
/// never invalidates stored user settings.
class ThemePreferencesService {
  ThemePreferencesService([this._prefs]);

  static const String themeModeKey = 'app_theme_mode';
  static const String accentPaletteKey = 'app_accent_palette';

  static const ThemeMode defaultThemeMode = ThemeMode.dark;
  static const AccentPalette defaultAccentPalette = AccentPalette.blue;

  final SharedPreferences? _prefs;

  /// Whether a [SharedPreferences] instance was preloaded for synchronous reads.
  bool get isPreloaded => _prefs != null;

  Future<SharedPreferences> _instance() async {
    return _prefs ?? await SharedPreferences.getInstance();
  }

  /// Synchronously reads saved theme mode when a preloaded [SharedPreferences]
  /// instance is available; otherwise returns [defaultThemeMode].
  ThemeMode readThemeModeSync() {
    if (_prefs == null) return defaultThemeMode;
    return parseThemeMode(_prefs.getString(themeModeKey));
  }

  /// Synchronously reads saved accent palette when a preloaded
  /// [SharedPreferences] instance is available; otherwise returns
  /// [defaultAccentPalette].
  AccentPalette readAccentPaletteSync() {
    if (_prefs == null) return defaultAccentPalette;
    return AccentPalette.fromStorageKey(_prefs.getString(accentPaletteKey));
  }

  /// Loads the persisted [ThemeMode], defaulting safely to [ThemeMode.dark].
  Future<ThemeMode> loadThemeMode() async {
    final prefs = await _instance();
    return parseThemeMode(prefs.getString(themeModeKey));
  }

  /// Loads the persisted [AccentPalette], defaulting safely to
  /// [AccentPalette.blue].
  Future<AccentPalette> loadAccentPalette() async {
    final prefs = await _instance();
    return AccentPalette.fromStorageKey(prefs.getString(accentPaletteKey));
  }

  /// Persists the selected [ThemeMode].
  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await _instance();
    await prefs.setString(themeModeKey, themeModeToStorageKey(mode));
  }

  /// Persists the selected [AccentPalette].
  Future<void> saveAccentPalette(AccentPalette palette) async {
    final prefs = await _instance();
    await prefs.setString(accentPaletteKey, palette.storageKey);
  }

  /// Converts a [ThemeMode] into its stable storage value.
  static String themeModeToStorageKey(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }

  /// Converts a stored string into a [ThemeMode], safely defaulting to
  /// [defaultThemeMode] for missing or invalid values.
  static ThemeMode parseThemeMode(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => defaultThemeMode,
    };
  }
}
