import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages the active [ThemeMode] across the CampusFlow application.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Sets a specific [ThemeMode].
  void setThemeMode(ThemeMode mode) {
    state = mode;
  }

  /// Cycles between light and dark modes based on current [brightness].
  void toggleLightDark(Brightness currentBrightness) {
    state = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }
}

/// Provides and controls the application's [ThemeMode].
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
