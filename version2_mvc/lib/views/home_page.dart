import 'package:flutter/material.dart';

import '../controllers/emission_controller.dart';
import 'app_router.dart';
import 'grille_emissions.dart';
import 'onglet_profil.dart';
import 'onglet_recherche.dart';
import 'theme/app_theme.dart';
import 'widgets/barre_categories.dart';
import 'widgets/mini_lecteur.dart';

/// VUE — Écran principal : AppBar, corps selon l'onglet, barre du bas.
/// Se reconstruit à chaque `notifyListeners()` du contrôleur.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});

  final EmissionController controller;

  static const List<String> _titres = [
    'Vos émissions en streaming',
    'Rechercher une émission',
    'Mon profil',
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final onglet = controller.ongletActif;
        final emissionActive = controller.emissionEnLecture;
        final diffusionActive = controller.diffusionEnLecture;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Rechercher',
              onPressed: () => controller.changerOnglet(1),
            ),
            title: Text(_titres[onglet]),
            actions: [
              IconButton(
                icon: Icon(
                  controller.modeListe
                      ? Icons.grid_view_rounded
                      : Icons.view_list,
                ),
                tooltip: controller.modeListe
                    ? 'Affichage en grille'
                    : 'Affichage en liste',
                onPressed: controller.basculerMode,
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: switch (onglet) {
                  0 => _accueil(context),
                  1 => OngletRecherche(controller: controller),
                  _ => OngletProfil(controller: controller),
                },
              ),
              if (emissionActive != null && diffusionActive != null)
                MiniLecteur(
                  emission: emissionActive,
                  diffusion: diffusionActive,
                  onStop: controller.arreterLecture,
                  onTap: () =>
                      AppRouter.versDetail(context, controller, emissionActive),
                ),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: onglet,
            selectedItemColor: AppTheme.violet,
            unselectedItemColor: AppTheme.texteSecondaire,
            backgroundColor: Colors.white,
            elevation: 8,
            type: BottomNavigationBarType.fixed,
            onTap: controller.changerOnglet,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Accueil',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: 'Recherche',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _accueil(BuildContext context) {
    if (controller.isLoading && controller.getEmissions().isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        BarreCategories(
          categories: controller.categoriesDisponibles,
          selection: controller.categorieSelectionnee,
          onSelect: controller.selectionnerCategorie,
        ),
        Expanded(
          child: GrilleEmissions(
            emissions: controller.emissionsAccueil,
            modeListe: controller.modeListe,
            estFavori: controller.estFavori,
            onToggleFavori: controller.toggleFavori,
            onTap: (e) => AppRouter.versDetail(context, controller, e),
          ),
        ),
      ],
    );
  }
}
