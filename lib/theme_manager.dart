import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeManager {
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier(ThemeMode.dark);

  static bool get isDarkMode =>
      themeMode.value == ThemeMode.dark;

  // LOAD SAVED THEME

  static Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    final isDark = prefs.getBool('isDarkMode') ?? true;

    themeMode.value =
        isDark ? ThemeMode.dark : ThemeMode.light;
  }

  // CHANGE AND SAVE THEME

  static Future<void> setTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setBool('isDarkMode', isDark);

    if (!saved) {
      throw Exception('Unable to save theme');
    }

    themeMode.value =
        isDark ? ThemeMode.dark : ThemeMode.light;
  }

  // DARK THEME

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,

    brightness: Brightness.dark,

    scaffoldBackgroundColor: Colors.black,

    primaryColor: Colors.purpleAccent,

    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.purpleAccent,
      brightness: Brightness.dark,
      primary: Colors.purpleAccent,
      surface: const Color(0xFF19131E),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      elevation: 0,
    ),

    cardColor: const Color(0xFF19131E),

    dividerColor: Colors.white12,

    iconTheme: const IconThemeData(
      color: Colors.purpleAccent,
    ),
  );

  // LIGHT THEME

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    brightness: Brightness.light,

    scaffoldBackgroundColor: const Color(0xFFF8F5FC),

    primaryColor: const Color(0xFF8B28D1),

    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF8B28D1),
      brightness: Brightness.light,
      primary: const Color(0xFF8B28D1),
      surface: Colors.white,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF8F5FC),
      foregroundColor: Color(0xFF21152D),
      elevation: 0,
    ),

    cardColor: Colors.white,

    dividerColor: const Color(0xFFE5D9EF),

    iconTheme: const IconThemeData(
      color: Color(0xFF8B28D1),
    ),
  );
}