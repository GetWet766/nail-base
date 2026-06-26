import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_provider.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return ThemeModeNotifier(hiveService);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final _hiveService;

  ThemeModeNotifier(this._hiveService)
      : super(_hiveService.getIsDarkTheme() ? ThemeMode.dark : ThemeMode.light);

  void toggleTheme() {
    if (state == ThemeMode.dark) {
      state = ThemeMode.light;
      _hiveService.saveIsDarkTheme(false);
    } else {
      state = ThemeMode.dark;
      _hiveService.saveIsDarkTheme(true);
    }
  }
}
