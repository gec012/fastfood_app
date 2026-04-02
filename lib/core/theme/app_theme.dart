import 'package:flutter/material.dart';

/// AppTheme centraliza todos los estilos visuales de la app.
/// Si querés cambiar un color o fuente, lo cambiás acá
/// y se aplica en toda la app automáticamente.
class AppTheme {
  // ── Colores principales ────────────────────────────────
  // Tomados del diseño de Stitch — color naranja de marca
  static const primaryColor    = Color(0xFFFF6933);
  // Fondo claro — casi blanco con tono cálido
  static const backgroundLight = Color(0xFFF8F6F5);
  // Fondo oscuro — para el dark mode
  static const backgroundDark  = Color(0xFF23140F);

  // ── Tema claro ─────────────────────────────────────────
  static ThemeData lightTheme = ThemeData(
    // Material 3 = diseño moderno de Google
    useMaterial3: true,

    // ColorScheme genera todos los colores derivados
    // a partir del color primario automáticamente
    colorScheme: ColorScheme.fromSeed(
      seedColor:  primaryColor,
      primary:    primaryColor,
      brightness: Brightness.light,
    ),

    // Color de fondo de todas las pantallas
    scaffoldBackgroundColor: backgroundLight,

    // Fuente global — la misma que usa el diseño de Stitch
    fontFamily: 'Plus Jakarta Sans',

    // ── AppBar ──────────────────────────────────────────
    // Estilo del header en todas las pantallas
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF1E293B), // color del texto e íconos
      elevation:       0,
      centerTitle:     true,
      titleTextStyle:  TextStyle(
        fontSize:   18,
        fontWeight: FontWeight.bold,
        color:      Color(0xFF1E293B),
      ),
    ),

    // ── Botones ─────────────────────────────────────────
    // Estilo global de ElevatedButton — el botón naranja principal
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,    // fondo naranja
        foregroundColor: Colors.white,    // texto blanco
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), // bordes redondeados
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        minimumSize: const Size(0, 48),
        textStyle: const TextStyle(
          fontSize:   16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),

    // ── Inputs ──────────────────────────────────────────
    // Estilo global de todos los TextFormField de la app
    inputDecorationTheme: InputDecorationTheme(
      filled:    true,
      fillColor: const Color(0xFFF1F5F9), // fondo gris claro
      // Borde normal — sin línea visible
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   BorderSide.none,
      ),
      // Borde cuando el campo está enfocado — naranja
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      // Borde cuando hay error de validación — rojo
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    ),
  );
}