import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData _make(Brightness brightness) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff27664d),
      brightness: brightness,
    ),
  );
  static ThemeData get light => _make(Brightness.light);
  static ThemeData get dark => _make(Brightness.dark);
}
