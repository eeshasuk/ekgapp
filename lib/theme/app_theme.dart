import 'package:flutter/material.dart';

class AppTheme {
  static const Color blush = Color(0xFFFFF1F5);
  static const Color blushStrong = Color(0xFFF53D8C);
  static const Color blushDark = Color(0xFFCC2A70);
  static const Color navy = Color(0xFF10233B);
  static const Color mutedText = Color(0xFF62748A);
  static const Color cardBorder = Color(0xFFF8D7E4);
  static const Color success = Color(0xFF198754);
  static const Color warning = Color(0xFFE67E22);

  static ThemeData get theme {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: blushStrong,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: blush,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: cardBorder),
        ),
      ),
    );
  }
}
