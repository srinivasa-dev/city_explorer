import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:city_explorer/core/constants/app_constants.dart';

// ── Theme State ──
class ThemeState extends Equatable {
  final ThemeMode themeMode;

  const ThemeState({this.themeMode = ThemeMode.system});

  @override
  List<Object> get props => [themeMode];
}

// ── Theme Cubit ──
/// Manages the app's theme mode (light / dark / system).
/// Persists user choice via SharedPreferences.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ThemeState()) {
    _loadTheme();
  }

  /// Loads the saved theme preference.
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(AppConstants.themeKey) ?? 0;
    emit(ThemeState(themeMode: ThemeMode.values[themeIndex]));
  }

  /// Toggles between light and dark mode.
  Future<void> toggleTheme() async {
    final newMode = state.themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await _setTheme(newMode);
  }

  /// Sets a specific theme mode.
  Future<void> setTheme(ThemeMode mode) async {
    await _setTheme(mode);
  }

  Future<void> _setTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.themeKey, mode.index);
    emit(ThemeState(themeMode: mode));
  }
}
