import 'package:flutter/material.dart';
class AppTheme {
  static const ink = Color(0xFF152B2A);
  static const green = Color(0xFF176E5D);
  static ThemeData light() => ThemeData(
    useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: green, brightness: Brightness.light, surface: const Color(0xFFFFFCF6)),
    scaffoldBackgroundColor: const Color(0xFFFFFCF6),
    textTheme: const TextTheme(displaySmall: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: ink, height: 1.1),
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: ink), titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ink),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5), bodyMedium: TextStyle(fontSize: 14, height: 1.45)),
    cardTheme: CardThemeData(color: Colors.white, elevation: 0, margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: Color(0xFFEDE8DD)))),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE6E0D5))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE6E0D5))),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 15, 16, 15)),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: Color(0xFFFFFCF6), indicatorColor: Color(0xFFD8ECE5)),
  );
}
