import 'package:flutter/material.dart';

class AppTheme {
  // Тёмная (синеватая) — по умолчанию
  static final dark = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF10192B),
    cardColor: const Color(0xFF1B2740),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF3DDC84),
      secondary: Color(0xFF3DDC84),
      surface: Color(0xFF1B2740),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF10192B),
      elevation: 0,
    ),
  );

  // Светлая
  static final light = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF5F7FA),
    cardColor: Colors.white,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF2E7D32),
      secondary: Color(0xFF2E7D32),
      surface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF5F7FA),
      elevation: 0,
    ),
  );
}