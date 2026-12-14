import 'package:flutter/material.dart';

class WmTokens {
  static const green = Color(0xFF16834A);
  static const greenPressed = Color(0xFF0E6337);
  static const lightBg = Color(0xFFF5F7F5);
  static const darkBg = Color(0xFF101713);
  static const lightSurface = Colors.white;
  static const darkSurface = Color(0xFF1B2620);
  static const lightText = Color(0xFF17211B);
  static const darkText = Color(0xFFF2F6F3);
  static const mutedLight = Color(0xFF59665E);
  static const mutedDark = Color(0xFFB3C0B7);
  static const borderLight = Color(0xFFDCE4DE);
  static const borderDark = Color(0xFF34443A);
  static const success = Color(0xFF0E6337);
  static const warning = Color(0xFF9A6500);
  static const error = Color(0xFFB3261E);

  static ThemeData theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
        seedColor: green,
        brightness: brightness,
        surface: dark ? darkSurface : lightSurface,
        primary: dark ? const Color(0xFF62D694) : greenPressed,
        error: const Color(0xFFB3261E));
    return ThemeData(
        useMaterial3: true,
        brightness: brightness,
        colorScheme: scheme,
        scaffoldBackgroundColor: dark ? darkBg : lightBg,
        appBarTheme: AppBarTheme(
            backgroundColor: dark ? darkBg : lightBg,
            foregroundColor: dark ? darkText : lightText,
            elevation: 0),
        cardTheme: CardThemeData(
            color: dark ? darkSurface : lightSurface,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: dark ? borderDark : borderLight))),
        textTheme: ThemeData(brightness: brightness)
            .textTheme
            .apply(
                bodyColor: dark ? darkText : lightText,
                displayColor: dark ? darkText : lightText)
            .copyWith(
              displayLarge: const TextStyle(
                  fontSize: 32,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.8),
              titleLarge: const TextStyle(
                  fontSize: 22, height: 1.27, fontWeight: FontWeight.w600),
              titleMedium: const TextStyle(
                  fontSize: 17, height: 1.4, fontWeight: FontWeight.w500),
              bodyLarge: const TextStyle(fontSize: 15, height: 1.47),
              bodyMedium: const TextStyle(fontSize: 14, height: 1.4),
              labelSmall: const TextStyle(fontSize: 13, height: 1.38),
            ),
        inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 15)));
  }
}
