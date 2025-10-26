import 'package:flutter/material.dart';

// Definimos nuestra paleta de colores principal
class AppTheme {
  static const Color primary = Colors.deepPurple;
  static const Color primaryDark = Color(0xFF4527A0); // Un púrpura más oscuro
  static const Color accent = Colors.pinkAccent;
  static const Color background = Colors.white;

  // =========================================================================
  // 🚀 DISEÑO CREATIVO: MAPA DE COLORES POR TIPO DE POKÉMON
  // =========================================================================
  static const Map<String, Color> _typeColors = {
    'normal': Color(0xFFA8A77A),
    'fire': Color(0xFFEE8130),
    'water': Color(0xFF6390F0),
    'grass': Color(0xFF7AC74C),
    'electric': Color(0xFFF7D02C),
    'ice': Color(0xFF96D9D6),
    'fighting': Color(0xFFC22E28),
    'poison': Color(0xFFA33EA1),
    'ground': Color(0xFFE2BF65),
    'flying': Color(0xFFA98FF3),
    'psychic': Color(0xFFF95587),
    'bug': Color(0xFFA6B91A),
    'rock': Color(0xFFB6A136),
    'ghost': Color(0xFF735797),
    'dragon': Color(0xFF6F35FC),
    'steel': Color(0xFFB7B7CE),
    'fairy': Color(0xFFD685AD),
    // Color por defecto en caso de un tipo no listado
    'unknown': primaryDark, 
  };

  // 🟢 MÉTODO PARA OBTENER EL COLOR DEL TIPO
  static Color getTypeColor(String type) {
    // Retorna el color del mapa o el color primario oscuro si no encuentra el tipo.
    return _typeColors[type.toLowerCase()] ?? primaryDark;
  }
  // =========================================================================

  // Método estático para obtener el tema de la aplicación
  static ThemeData lightTheme() {
    return ThemeData(
      // 1. Color Primario: Se usa en AppBar, botones, etc.
      primaryColor: primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: accent,
        background: background,
      ),
      // 2. Estilo de Textos
      textTheme: const TextTheme(
        // Estilo de título principal
        headlineLarge: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 28,
          color: primaryDark,
        ),
        // Estilo para el cuerpo del texto
        bodyMedium: TextStyle(
          fontSize: 16,
          color: Colors.black87,
        ),
      ),
      // 3. Estilo de la AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        elevation: 0, // Quitamos la sombra para un diseño plano
        titleTextStyle: TextStyle(
          color: background,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: background),
      ),
      // 4. Estilo de Botones
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
      useMaterial3: true,
    );
  }
}