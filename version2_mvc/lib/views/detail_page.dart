import 'package:flutter/material.dart';

import '../controllers/emission_controller.dart';
import '../models/diffusion.dart';
import '../models/emission.dart';
import 'carte_emission.dart';
import 'theme/app_theme.dart';
import 'widgets/mini_lecteur.dart';

/// VUE — Détail d'une émission.
/// Reçoit l'émission ET ses diffusions déjà prêtes : aucun calcul ici.
class DetailPage extends StatelessWidget {
  const DetailPage({
    super.key,
    required this.emission,
    required this.diffusions,
    required this.controller,
    this.heroSuffix = '',
  });

  final Emission emission;
  final List<Diffusion> diffusions;
  final EmissionController controller;
  final String heroSuffix;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final favori = controller.estFavori(emission);
        final emissionActive = controller.emissionEnLecture;
        final diffusionActive = controller.diffusionEnLecture;

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: CircleAvatar(
                backgroundColor: Colors.black38,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  tooltip: 'Retour',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CircleAvatar(
                  backgroundColor: Colors.black38,
                  child: IconButton(
                    tooltip:
                        favori ? 'Retirer des favoris' : 'Ajouter aux favoris',
                    icon: Icon(
                      favori ? Icons.favorite : Icons.favorite_border,
                      color: favori ? Colors.redAccent : Colors.white,
                    ),
                    onPressed: () => controller.toggleFavori(emission),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Stack(
                children: [
                  Hero(
                    tag: CarteEmission.heroTag(emission, suffix: heroSuffix),
                    child: Image.asset(
                      emission.cheminImage,
                      height: 280,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withAlpha(115),
                            Colors.transparent,
                            Colors.black.withAlpha(45),
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.violet, AppTheme.violetFonce],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      emission.nom,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.radio,
                            size: 15, color: Colors.white70),
                        const SizedBox(width: 6),
                        Text(
                          '${emission.chaine} · ${emission.categorie}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${diffusions.length} diffusions',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  itemCount: diffusions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final d = diffusions[i];
                    final enLecture = controller.estEnLecture(emission, d);
                    return _LigneDiffusion(
                      diffusion: d,
                      enLecture: enLecture,
                      onToggleLecture: () {
                        final demarree =
                            controller.basculerLecture(emission, d);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                demarree
                                    ? 'Lecture de « ${d.titre} » (${d.dureeFormatee})'
                                    : 'Lecture de « ${d.titre} » mise en pause',
                              ),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                      },
                    );
                  },
                ),
              ),
              if (emissionActive != null && diffusionActive != null)
                SafeArea(
                  top: false,
                  child: MiniLecteur(
                    emission: emissionActive,
                    diffusion: diffusionActive,
                    onStop: controller.arreterLecture,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _LigneDiffusion extends StatelessWidget {
  const _LigneDiffusion({
    required this.diffusion,
    required this.enLecture,
    required this.onToggleLecture,
  });

  final Diffusion diffusion;
  final bool enLecture;
  final VoidCallback onToggleLecture;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: enLecture ? AppTheme.violetClair : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: enLecture
              ? AppTheme.violet.withAlpha(110)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              enLecture ? Icons.pause_circle_filled : Icons.volume_up,
              color: AppTheme.violet,
            ),
            tooltip: enLecture ? 'Mettre en pause' : 'Écouter',
            onPressed: onToggleLecture,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  diffusion.titre,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textePrincipal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Date: ${diffusion.dateFormatee}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.texteSecondaire,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: enLecture ? Colors.white : AppTheme.violetClair,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              diffusion.dureeFormatee,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.violet,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
