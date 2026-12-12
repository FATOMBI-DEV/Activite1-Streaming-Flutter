import 'package:flutter/material.dart';

import '../controllers/emission_controller.dart';
import '../models/emission.dart';
import 'detail_page.dart';

/// VUE — Routeur dédié : seul endroit où l'on appelle `Navigator`.
class AppRouter {
  const AppRouter._();

  static Future<void> versDetail(
    BuildContext context,
    EmissionController controller,
    Emission emission, {
    String heroSuffix = '',
  }) {
    // Le contrôleur « prépare » la sélection, la vue navigue.
    final choisie = controller.onEmissionSelected(emission);
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailPage(
          emission: choisie,
          diffusions: controller.diffusionsPour(choisie),
          controller: controller,
          heroSuffix: heroSuffix,
        ),
      ),
    );
  }
}
