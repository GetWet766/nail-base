import 'package:flutter/material.dart';

class AppTheme {
  static const _seedColor = Colors.pink;

  static ColorScheme _buildColorScheme(Brightness brightness) {
    return ColorScheme.fromSeed(brightness: brightness, seedColor: _seedColor);
  }

  static AppBarThemeData _appBarTheme(ColorScheme colorScheme) {
    return AppBarThemeData(
      backgroundColor: colorScheme.surfaceContainer,
      centerTitle: true,
    );
  }

  static NavigationBarThemeData _navigationBarTheme(ColorScheme colorScheme) {
    return NavigationBarThemeData(
      backgroundColor: colorScheme.surfaceContainer,
    );
  }

  static CardThemeData _cardTheme(ColorScheme colorScheme) {
    return CardThemeData(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  static InputDecorationThemeData _inputDecorationTheme(
    ColorScheme colorScheme,
  ) {
    return InputDecorationThemeData(
      filled: true,
      fillColor: colorScheme.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: colorScheme.onSurface.withValues(alpha: 0.08),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.08),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: colorScheme.outline.withValues(alpha: 0.08),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    const brightness = Brightness.dark;
    final colorScheme = _buildColorScheme(brightness);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      appBarTheme: _appBarTheme(colorScheme),
      navigationBarTheme: _navigationBarTheme(colorScheme),
      cardTheme: _cardTheme(colorScheme),
      inputDecorationTheme: _inputDecorationTheme(colorScheme),
    );
  }

  static ThemeData get lightTheme {
    const brightness = Brightness.light;
    final colorScheme = _buildColorScheme(brightness);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      appBarTheme: _appBarTheme(colorScheme),
      navigationBarTheme: _navigationBarTheme(colorScheme),
      cardTheme: _cardTheme(colorScheme),
      inputDecorationTheme: _inputDecorationTheme(colorScheme),
    );
  }
}
