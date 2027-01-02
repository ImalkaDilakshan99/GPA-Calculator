import 'package:flutter/material.dart';

/// Supported dynamic accent palettes for the GPA Calculator application.
///
/// Each palette stores a stable [storageKey] used for persistence so display
/// labels can be refined without breaking saved user preferences.
enum AccentPalette {
  blue(
    storageKey: 'blue',
    label: 'Blue',
    seedColor: Color(0xFF3B82F6),
    darkAccent: Color(0xFF60A5FA),
    lightAccent: Color(0xFF2563EB),
    hexCode: '#3B82F6',
  ),
  purple(
    storageKey: 'purple',
    label: 'Purple',
    seedColor: Color(0xFF8B5CF6),
    darkAccent: Color(0xFFA78BFA),
    lightAccent: Color(0xFF7C3AED),
    hexCode: '#8B5CF6',
  ),
  green(
    storageKey: 'green',
    label: 'Green',
    seedColor: Color(0xFF10B981),
    darkAccent: Color(0xFF34D399),
    lightAccent: Color(0xFF059669),
    hexCode: '#10B981',
  ),
  pink(
    storageKey: 'pink',
    label: 'Pink',
    seedColor: Color(0xFFEC4899),
    darkAccent: Color(0xFFF472B6),
    lightAccent: Color(0xFFDB2777),
    hexCode: '#EC4899',
  );

  const AccentPalette({
    required this.storageKey,
    required this.label,
    required this.seedColor,
    required this.darkAccent,
    required this.lightAccent,
    required this.hexCode,
  });

  /// Stable identifier persisted in local preferences.
  final String storageKey;

  /// Human-readable name displayed in the theme customizer.
  final String label;

  /// Seed color used for Material 3 `ColorScheme.fromSeed`.
  final Color seedColor;

  /// Slightly lifted accent color for crisp readability on dark surfaces.
  final Color darkAccent;

  /// Slightly deepened accent color for crisp readability on light surfaces.
  final Color lightAccent;

  /// Hex string shown for accessibility / metadata.
  final String hexCode;

  /// Resolves the appropriate accent foreground color for the given [brightness].
  Color accentFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkAccent : lightAccent;
  }

  /// Resolves a stored key back into an [AccentPalette], safely defaulting
  /// to [AccentPalette.blue] for missing or unrecognized values.
  static AccentPalette fromStorageKey(String? key) {
    if (key == null) return AccentPalette.blue;
    for (final palette in AccentPalette.values) {
      if (palette.storageKey == key) {
        return palette;
      }
    }
    return AccentPalette.blue;
  }
}
