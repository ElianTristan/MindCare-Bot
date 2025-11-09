import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Enum para los modos de tema
enum ThemeMode { light, dark, system }

class AppTheme {
  // Colores para tema claro
  static const _lightColors = {
    'primary': Color(0xFF6366F1),
    'secondary': Color(0xFF8B5CF6),
    'background': Color(0xFFF8FAFC),
    'surface': Color(0xFFFFFFFF),
    'textPrimary': Color(0xFF1E293B),
    'textSecondary': Color(0xFF64748B),
    'border': Color(0xFFE2E8F0),
    'success': Color(0xFF10B981),
    'warning': Color(0xFFF59E0B),
    'error': Color(0xFFEF4444),
  };

  // Colores para tema oscuro
  static const _darkColors = {
    'primary': Color(0xFF818CF8),
    'secondary': Color(0xFFA78BFA),
    'background': Color(0xFF0F172A),
    'surface': Color(0xFF1E293B),
    'textPrimary': Color(0xFFF1F5F9),
    'textSecondary': Color(0xFF94A3B8),
    'border': Color(0xFF334155),
    'success': Color(0xFF34D399),
    'warning': Color(0xFFFBBF24),
    'error': Color(0xFFF87171),
  };

  // Tema claro
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: _lightColors['primary']!,
        secondary: _lightColors['secondary']!,
        background: _lightColors['background']!,
        surface: _lightColors['surface']!,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onBackground: _lightColors['textPrimary']!,
        onSurface: _lightColors['textPrimary']!,
        error: _lightColors['error']!,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: _lightColors['background'],
      appBarTheme: AppBarTheme(
        backgroundColor: _lightColors['surface'],
        foregroundColor: _lightColors['textPrimary'],
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: _lightColors['textPrimary'],
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardTheme(
        color: _lightColors['surface'],
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _lightColors['primary'],
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightColors['surface'],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _lightColors['border']!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _lightColors['border']!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _lightColors['primary']!, width: 2),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: _lightColors['surface'],
        selectedItemColor: _lightColors['primary'],
        unselectedItemColor: _lightColors['textSecondary'],
        elevation: 8,
      ),
    );
  }

  // Tema oscuro
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: _darkColors['primary']!,
        secondary: _darkColors['secondary']!,
        background: _darkColors['background']!,
        surface: _darkColors['surface']!,
        onPrimary: _darkColors['background']!,
        onSecondary: _darkColors['background']!,
        onBackground: _darkColors['textPrimary']!,
        onSurface: _darkColors['textPrimary']!,
        error: _darkColors['error']!,
        onError: _darkColors['background']!,
      ),
      scaffoldBackgroundColor: _darkColors['background'],
      appBarTheme: AppBarTheme(
        backgroundColor: _darkColors['surface'],
        foregroundColor: _darkColors['textPrimary'],
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          color: _darkColors['textPrimary'],
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardTheme(
        color: _darkColors['surface'],
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _darkColors['primary'],
          foregroundColor: _darkColors['background'],
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _darkColors['surface'],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _darkColors['border']!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _darkColors['border']!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _darkColors['primary']!, width: 2),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: _darkColors['surface'],
        selectedItemColor: _darkColors['primary'],
        unselectedItemColor: _darkColors['textSecondary'],
        elevation: 8,
      ),
    );
  }

  // Colores dinámicos según el tema actual
  static AppColors colorsForBrightness(Brightness brightness) {
    return brightness == Brightness.light
        ? AppColors.light()
        : AppColors.dark();
  }
}

// Clase de colores que se adapta al tema
class AppColors {
  final Color primary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color borderLight;
  final Color success;
  final Color warning;
  final Color error;

  const AppColors({
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.borderLight,
    required this.success,
    required this.warning,
    required this.error,
  });

  // Colores para tema claro
  factory AppColors.light() {
    return const AppColors(
      primary: Color(0xFF6366F1),
      secondary: Color(0xFF8B5CF6),
      background: Color(0xFFF8FAFC),
      surface: Color(0xFFFFFFFF),
      textPrimary: Color(0xFF1E293B),
      textSecondary: Color(0xFF64748B),
      border: Color(0xFFE2E8F0),
      borderLight: Color(0xFFF1F5F9),
      success: Color(0xFF10B981),
      warning: Color(0xFFF59E0B),
      error: Color(0xFFEF4444),
    );
  }

  // Colores para tema oscuro
  factory AppColors.dark() {
    return const AppColors(
      primary: Color(0xFF818CF8),
      secondary: Color(0xFFA78BFA),
      background: Color(0xFF0F172A),
      surface: Color(0xFF1E293B),
      textPrimary: Color(0xFFF1F5F9),
      textSecondary: Color(0xFF94A3B8),
      border: Color(0xFF334155),
      borderLight: Color(0xFF475569),
      success: Color(0xFF34D399),
      warning: Color(0xFFFBBF24),
      error: Color(0xFFF87171),
    );
  }

  // Para compatibilidad con código existente
  static const Color primary = Color(0xFF6366F1);
  static const Color secondary = Color(0xFF8B5CF6);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
}