import 'package:flutter/material.dart';

/// VUE — Thème centralisé : une seule source de vérité pour les couleurs.
class AppTheme {
  const AppTheme._();

  static const Color violet = Color(0xFF512DA8);
  static const Color violetFonce = Color(0xFF3F1D8C);
  static const Color violetClair = Color(0xFFEDE7F6);
  static const Color ambre = Colors.amber;
  static const Color fond = Color(0xFFF6F6FA);
  static const Color textePrincipal = Color(0xFF1A1A2E);
  static const Color texteSecondaire = Color(0xFF6B7280);

  static ThemeData get clair => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: violet,
          primary: violet,
        ),
        scaffoldBackgroundColor: fond,
        appBarTheme: const AppBarTheme(
          backgroundColor: ambre,
          foregroundColor: Colors.black87,
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 1,
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      );
}
