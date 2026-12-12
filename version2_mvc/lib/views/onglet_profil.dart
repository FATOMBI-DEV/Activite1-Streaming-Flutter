import 'package:flutter/material.dart';

import '../controllers/emission_controller.dart';
import 'app_router.dart';
import 'carte_emission.dart';
import 'theme/app_theme.dart';

/// VUE — Onglet « Profil » : résumé auditeur et liste des favoris.
class OngletProfil extends StatelessWidget {
  const OngletProfil({super.key, required this.controller});

  final EmissionController controller;

  @override
  Widget build(BuildContext context) {
    final favoris = controller.favoris;
    final total = controller.getEmissions().length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.violet, AppTheme.violetFonce],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.violet.withAlpha(60),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Auditeur Streaming',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$total émissions disponibles · ${favoris.length} favori(s)',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Mes émissions favorites',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textePrincipal,
                  ),
            ),
          ),
          const SizedBox(height: 12),
          if (favoris.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Column(
                children: [
                  Icon(Icons.favorite_border,
                      size: 36, color: AppTheme.texteSecondaire),
                  SizedBox(height: 8),
                  Text(
                    'Aucun favori pour le moment.\nAppuyez sur le cœur d\'une émission pour l\'ajouter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.texteSecondaire,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            )
          else
            for (final e in favoris)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CarteEmission(
                  emission: e,
                  modeListe: true,
                  estFavori: true,
                  heroSuffix: '-profil',
                  onToggleFavori: () => controller.toggleFavori(e),
                  onTap: () => AppRouter.versDetail(
                    context,
                    controller,
                    e,
                    heroSuffix: '-profil',
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
