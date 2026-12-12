import 'package:flutter/material.dart';
import 'package:responsive_grid/responsive_grid.dart';

import '../models/emission.dart';
import 'carte_emission.dart';
import 'theme/app_theme.dart';

/// VUE — Grille réactive : reçoit une liste d'émissions et un callback `onTap`.
class GrilleEmissions extends StatelessWidget {
  const GrilleEmissions({
    super.key,
    required this.emissions,
    required this.onTap,
    this.modeListe = false,
    this.estFavori,
    this.onToggleFavori,
  });

  final List<Emission> emissions;
  final ValueChanged<Emission> onTap;

  /// En mode liste, une seule colonne (cartes horizontales).
  final bool modeListe;

  /// Fonctions optionnelles pour afficher/basculer l'état favori d'une carte.
  final bool Function(Emission)? estFavori;
  final ValueChanged<Emission>? onToggleFavori;

  @override
  Widget build(BuildContext context) {
    if (emissions.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.podcasts, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            const Text(
              'Aucune émission trouvée.',
              style: TextStyle(color: AppTheme.texteSecondaire),
            ),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 16).clamp(0, double.infinity),
            ),
            child: Center(
              child: ResponsiveGridList(
                desiredItemWidth: modeListe ? 640 : 165,
                minSpacing: 6,
                scroll: false,
                children: [
                  for (final e in emissions)
                    CarteEmission(
                      emission: e,
                      modeListe: modeListe,
                      estFavori: estFavori?.call(e) ?? false,
                      onToggleFavori: onToggleFavori == null
                          ? null
                          : () => onToggleFavori!(e),
                      onTap: () => onTap(e),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
