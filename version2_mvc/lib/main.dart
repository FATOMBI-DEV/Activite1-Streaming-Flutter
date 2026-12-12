import 'package:flutter/material.dart';

import 'controllers/emission_controller.dart';
import 'views/streaming_app.dart';

/// Point d'assemblage : on crée le contrôleur, on lance le chargement des
/// données, puis on le passe à la vue racine (injection par constructeur).
void main() {
  final controller = EmissionController()..loadEmissions();
  runApp(StreamingApp(controller: controller));
}
