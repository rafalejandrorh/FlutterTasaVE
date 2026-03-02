import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final base = ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo);
    return base.copyWith(
      scaffoldBackgroundColor: Colors.grey[50],
      cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(vertical: 8)),
      appBarTheme: base.appBarTheme.copyWith(centerTitle: true),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}
