import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final Color _lightPrimaryColor = const Color(0xFF007BFF);
  static final Color _lightOnSurfaceColor = const Color(0xFF1D1D1F);
  static final Color _lightBackgroundColor = const Color(0xFFF0F2F5);
  static final Color _lightCardColor = Colors.white;

  static final Color _darkPrimaryColor = const Color(0xFF0A84FF);
  static final Color _darkOnSurfaceColor = const Color(0xFFE1E1E1);
  static final Color _darkBackgroundColor = const Color(0xFF121212);
  static final Color _darkCardColor = const Color(0xFF1E1E1E);

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: _lightPrimaryColor,
    scaffoldBackgroundColor: _lightBackgroundColor,
    cardColor: _lightCardColor,
    textTheme: GoogleFonts.interTextTheme().apply(
      bodyColor: _lightOnSurfaceColor,
      displayColor: _lightOnSurfaceColor,
    ),
    colorScheme: ColorScheme.light(
      primary: _lightPrimaryColor,
      secondary: _lightPrimaryColor,
      background: _lightBackgroundColor,
      surface: _lightCardColor,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onBackground: _lightOnSurfaceColor,
      onSurface: _lightOnSurfaceColor,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: _lightOnSurfaceColor),
      titleTextStyle: GoogleFonts.inter(
        color: _lightOnSurfaceColor,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.transparent,
      selectedItemColor: _lightPrimaryColor,
      unselectedItemColor: Colors.grey.shade600,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _lightPrimaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: _darkPrimaryColor,
    scaffoldBackgroundColor: Colors.black,
    cardColor: _darkCardColor,
    textTheme: GoogleFonts.interTextTheme().apply(
      bodyColor: _darkOnSurfaceColor,
      displayColor: _darkOnSurfaceColor,
    ),
    colorScheme: ColorScheme.dark(
      primary: _darkPrimaryColor,
      secondary: _darkPrimaryColor,
      background: _darkBackgroundColor,
      surface: _darkCardColor,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onBackground: _darkOnSurfaceColor,
      onSurface: _darkOnSurfaceColor,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: _darkOnSurfaceColor),
      titleTextStyle: GoogleFonts.inter(
        color: _darkOnSurfaceColor,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.transparent,
      selectedItemColor: _darkPrimaryColor,
      unselectedItemColor: Colors.grey.shade500,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkPrimaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
  );
}