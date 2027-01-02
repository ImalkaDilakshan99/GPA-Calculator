import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/services/theme_preferences_service.dart';
import 'package:gpa_calculator/core/theme/accent_palette.dart';

/// Immutable state representing the user's current appearance settings.
@immutable
class ThemeSettingsState {
  const ThemeSettingsState({
    this.themeMode = ThemePreferencesService.defaultThemeMode,
    this.accentPalette = ThemePreferencesService.defaultAccentPalette,
  });

  final ThemeMode themeMode;
  final AccentPalette accentPalette;

  ThemeSettingsState copyWith({
    ThemeMode? themeMode,
    AccentPalette? accentPalette,
  }) {
    return ThemeSettingsState(
      themeMode: themeMode ?? this.themeMode,
      accentPalette: accentPalette ?? this.accentPalette,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ThemeSettingsState &&
        other.themeMode == themeMode &&
        other.accentPalette == accentPalette;
  }

  @override
  int get hashCode => Object.hash(themeMode, accentPalette);
}

/// Provides the [ThemePreferencesService] used to persist appearance settings.
///
/// Overridden in `main()` with a preloaded [SharedPreferences] instance so the
/// app boots directly into the user's saved theme with zero flash.
final themePreferencesServiceProvider = Provider<ThemePreferencesService>(
  (ref) => ThemePreferencesService(),
);

/// Manages the active [ThemeMode] and [AccentPalette] across the entire app.
class ThemeSettingsNotifier extends Notifier<ThemeSettingsState> {
  bool _hydrated = false;
  bool _userUpdated = false;

  @override
  ThemeSettingsState build() {
    final service = ref.watch(themePreferencesServiceProvider);
    final initialState = ThemeSettingsState(
      themeMode: service.readThemeModeSync(),
      accentPalette: service.readAccentPaletteSync(),
    );

    // If SharedPreferences wasn't preloaded (e.g. in isolated widget tests),
    // asynchronously hydrate from disk once without overwriting user changes.
    if (!service.isPreloaded && !_hydrated) {
      _hydrated = true;
      _hydrateFromStorage(service);
    }

    return initialState;
  }

  Future<void> _hydrateFromStorage(ThemePreferencesService service) async {
    try {
      final mode = await service.loadThemeMode();
      final palette = await service.loadAccentPalette();
      if (_userUpdated) return;
      if (state.themeMode != mode || state.accentPalette != palette) {
        state = ThemeSettingsState(themeMode: mode, accentPalette: palette);
      }
    } catch (_) {
      // Fall back to safe defaults if preferences storage is unavailable.
    }
  }

  /// Updates the active [ThemeMode] immediately and persists it.
  Future<void> setThemeMode(ThemeMode mode) async {
    _userUpdated = true;
    if (state.themeMode == mode) return;
    state = state.copyWith(themeMode: mode);
    try {
      await ref.read(themePreferencesServiceProvider).saveThemeMode(mode);
    } catch (_) {
      // Keep the in-memory theme applied even if persistence fails.
    }
  }

  /// Updates the active [AccentPalette] immediately and persists it.
  Future<void> setAccentPalette(AccentPalette palette) async {
    _userUpdated = true;
    if (state.accentPalette == palette) return;
    state = state.copyWith(accentPalette: palette);
    try {
      await ref.read(themePreferencesServiceProvider).saveAccentPalette(palette);
    } catch (_) {
      // Keep the in-memory accent applied even if persistence fails.
    }
  }
}

/// Primary Riverpod 3.x provider for application theme settings.
final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettingsState>(
  ThemeSettingsNotifier.new,
);
