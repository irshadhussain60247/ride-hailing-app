import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/di/injection_container.dart';
import '../../core/services/local_storage_service.dart';

class ThemeNotifier extends StateNotifier<ThemeMode> {
  final LocalStorageService _storage;

  ThemeNotifier(this._storage) : super(_loadInitial(_storage));

  static ThemeMode _loadInitial(LocalStorageService storage) {
    final saved = storage.getString(AppConstants.themeModeKey);
    return switch (saved) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<void> toggleTheme(bool isDark) async {
    final next = isDark ? ThemeMode.dark : ThemeMode.light;
    state = next;
    await _storage.saveString(
      AppConstants.themeModeKey,
      isDark ? 'dark' : 'light',
    );
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier(ref.watch(localStorageServiceProvider));
});
