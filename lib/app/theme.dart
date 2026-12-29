import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const ink = Color(0xff101010);
  static const charcoal = Color(0xff242424);
  static const lime = Color(0xffdfff38);
  static const paper = Color(0xfff5f5f5);
  static const white = Colors.white;
  static const muted = Color(0xff999999);
  static const gap = 8.0;
  static const inset = 16.0;
  static const gutter = 24.0;
  static const radius = 24.0;

  static final dark = _build(true);
  static final light = _build(false);

  static ThemeData _build(bool dark) {
    final brightness = dark ? Brightness.dark : Brightness.light;
    final fg = dark ? white : ink;
    final scheme = ColorScheme.fromSeed(seedColor: lime, brightness: brightness)
        .copyWith(
          surface: dark ? ink : paper,
          onSurface: fg,
          surfaceContainer: dark ? charcoal : white,
          onSurfaceVariant: dark ? muted : const Color(0xff595959),
          primary: dark ? lime : ink,
          onPrimary: dark ? ink : white,
        );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: scheme.onSurfaceVariant),
    );
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: base.textTheme.copyWith(
        headlineLarge: TextStyle(
          fontSize: 36,
          height: 1.1,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.4,
          color: fg,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          height: 1.2,
          fontWeight: FontWeight.w600,
          letterSpacing: -.5,
          color: fg,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: lime,
          foregroundColor: ink,
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
    );
  }
}
