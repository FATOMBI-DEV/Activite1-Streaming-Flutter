import 'package:flutter/material.dart';

import '../controllers/emission_controller.dart';
import 'home_page.dart';
import 'theme/app_theme.dart';

/// VUE — Widget racine : reçoit le contrôleur et le passe à la page d'accueil.
class StreamingApp extends StatelessWidget {
  const StreamingApp({super.key, required this.controller});

  final EmissionController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Émissions en streaming',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.clair,
      home: HomePage(controller: controller),
    );
  }
}
