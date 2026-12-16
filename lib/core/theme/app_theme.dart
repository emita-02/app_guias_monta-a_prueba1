import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const forest = Color(0xFF183B32);
  static const pine = Color(0xFF315D4A);
  static const canvas = Color(0xFFF3F5F0);
  static const ink = Color(0xFF1D2B26);
  static const amber = Color(0xFFE6A15B);
  static const paleGreen = Color(0xFFE6EEE7);

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: pine,
      brightness: Brightness.light,
    ).copyWith(primary: forest, secondary: amber, surface: Colors.white),
    scaffoldBackgroundColor: canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: canvas,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}
