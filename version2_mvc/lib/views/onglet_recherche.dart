import 'package:flutter/material.dart';

import '../controllers/emission_controller.dart';
import 'app_router.dart';
import 'grille_emissions.dart';
import 'theme/app_theme.dart';
import 'widgets/barre_categories.dart';

/// VUE — Onglet « Recherche » : champ de saisie, catégories + résultats filtrés.
/// La saisie est remontée au contrôleur, qui filtre via le modèle.
class OngletRecherche extends StatefulWidget {
  const OngletRecherche({super.key, required this.controller});

  final EmissionController controller;

  @override
  State<OngletRecherche> createState() => _EtatOngletRecherche();
}

class _EtatOngletRecherche extends State<OngletRecherche> {
  late final TextEditingController _champ =
      TextEditingController(text: widget.controller.requete);

  @override
  void dispose() {
    _champ.dispose();
    super.dispose();
  }

  void _vider() {
    _champ.clear();
    widget.controller.rechercher('');
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: TextField(
            controller: _champ,
            onChanged: c.rechercher,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Nom d\'émission, radio ou thème…',
              prefixIcon: const Icon(Icons.search, color: AppTheme.violet),
              suffixIcon: c.requete.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Effacer',
                      onPressed: _vider,
                    ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppTheme.violet, width: 1.5),
              ),
            ),
          ),
        ),
        BarreCategories(
          categories: c.categoriesDisponibles,
          selection: c.categorieSelectionnee,
          onSelect: c.selectionnerCategorie,
        ),
        Expanded(
          child: GrilleEmissions(
            emissions: c.emissionsFiltrees,
            modeListe: c.modeListe,
            estFavori: c.estFavori,
            onToggleFavori: c.toggleFavori,
            onTap: (e) => AppRouter.versDetail(context, c, e),
          ),
        ),
      ],
    );
  }
}
