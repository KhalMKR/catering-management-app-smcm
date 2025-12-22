import 'package:flutter/material.dart';

class AppTheme {
  // Define your signature Gold and Black colors
  static const Color primaryGold = Color(0xFFD4AF37); // Classic Metallic Gold
  static const Color backgroundBlack = Color(0xFF121212); // Deep Charcoal Black
  static const Color cardGrey = Color(0xFF1E1E1E); // Lighter black for cards

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.dark, // Set dark mode base
      primaryColor: primaryGold,
      scaffoldBackgroundColor: backgroundBlack,

      // Theme for the App Bar
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundBlack,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: primaryGold,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: primaryGold),
      ),

      // Theme for Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGold,
          foregroundColor: Colors.black,
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      // Theme for Text
      textTheme: const TextTheme(
        headlineMedium: TextStyle(color: primaryGold, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: Colors.white70),
        bodyMedium: TextStyle(color: Colors.white60),
      ),
    );
  }
}