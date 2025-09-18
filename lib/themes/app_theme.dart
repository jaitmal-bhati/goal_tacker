// themes/app_theme.dart
import 'package:flutter/material.dart';
class AppTheme {
  static ThemeData lightTheme = ThemeData(

    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary:  const Color(0xFF263040),
      onPrimary: Colors.black,
      secondary:  const Color(0xFF2F4663),
      surface: const Color(0xFFFFFFFF),
      error: Color(0xffe46060),
      onError: Colors.orangeAccent,
      onSecondary:  Colors.blue,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor:  Color(0xFF263040),
      foregroundColor: Colors.white,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Color(0xffdcdcea),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor:  Color(0xFF3A537B),
      foregroundColor: Colors.white,
    ),
    textTheme: TextTheme(
    titleLarge: TextStyle(
      color: Colors.black,
    ),
  )
  );

  static ThemeData darkTheme = ThemeData(

    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary:  Color(0xFFBEBEDF),
      secondary:  Color(0xFF8484DB),
      surface: Color(0xFF2B2D30),
       error: Colors.red,
      onError: Colors.orangeAccent,
      onSecondary:  Colors.blue,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: Color(0xFF1E1F22),
      foregroundColor: Color(0xFFE1E2E1),
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,

      ),
    ),
    textTheme: TextTheme(
    titleLarge: TextStyle(
      color: Colors.white,
    ),
  ),
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Color(0xFF4C4D52),
    ),
    );
}
