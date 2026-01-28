import 'package:flutter/material.dart';

class AppTheme {
  // Colores base
  static const Color primaryColor = Color(0xFF7E57C2); // El color que pusiste
  static const Color primaryTextColor =
      Color(0xFF31373F); // Versión más oscura del color primario
  static const Color secondaryColor =
      Color(0xFF909BA7); // Gris para bordes/textos
  static const Color scaffoldBackgroundColor = Colors.white;

  // Fuente Global
  static const String fontFamily = 'LeagueSpartan';

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily, // Aplicar fuente a toda la app

      // Esquema de Colores
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        background: scaffoldBackgroundColor,
      ),
      scaffoldBackgroundColor: scaffoldBackgroundColor,

      // --- TEMA DE TEXTOS (Titulos, Subtitulos, etc) ---
      textTheme: const TextTheme(
        // Títulos Grandes (Ej: Pantallas de Bienvenida)
        displayLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w500, // Bold
          color: primaryTextColor,
        ),
        displaySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400, // Bold
          color: secondaryColor,
        ),
        bodyMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400, // Regular
          color: Colors.white,
        ),
        // Títulos Medianos (Ej: Encabezados de sección)
        /*headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600, // SemiBold
          color: Colors.black87,
        ),
        // Subtítulos o Labels importantes
        titleMedium: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500, // Medium
          color: secondaryColor,
        ),
        // Texto normal (Párrafos)
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400, // Regular
          color: Colors.black87,
        ),*/
      ),

      // --- TEMA DE INPUTS (Lo que arreglamos antes) ---
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        fillColor: Colors.grey[50],
        hintStyle: const TextStyle(color: secondaryColor),
        suffixIconColor: const Color(0xFF31373F),

        // Borde General
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: secondaryColor, width: 0.5),
        ),
        // Borde cuando NO escribes (Quieto)
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: secondaryColor, width: 0.5),
        ),
        // Borde cuando SÍ escribes (Foco)
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),

      // --- TEMA DE BOTONES ---
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(
              fontFamily: fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
