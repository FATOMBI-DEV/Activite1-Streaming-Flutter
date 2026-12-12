import 'package:flutter/material.dart';

import '../models/emission.dart';
import 'theme/app_theme.dart';

/// VUE — Carte purement visuelle : reçoit une [Emission] et un callback.
class CarteEmission extends StatelessWidget {
  const CarteEmission({
    super.key,
    required this.emission,
    required this.onTap,
    this.modeListe = false,
    this.estFavori = false,
    this.onToggleFavori,
    this.heroSuffix = '',
  });

  final Emission emission;
  final VoidCallback onTap;
  final bool modeListe;
  final bool estFavori;
  final VoidCallback? onToggleFavori;
  final String heroSuffix;

  /// Étiquette Hero partagée avec la page de détail.
  static String heroTag(Emission e, {String suffix = ''}) =>
      'emission-${e.id}$suffix';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Semantics(
        button: true,
        label: '${emission.nom}, ${emission.chaine}',
        child: Material(
          color: Colors.white,
          elevation: 3,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: modeListe ? _contenuListe() : _contenuGrille(),
          ),
        ),
      ),
    );
  }

  Widget _contenuGrille() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            Hero(
              tag: heroTag(emission, suffix: heroSuffix),
              child: Image.asset(
                emission.cheminImage,
                height: 128,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  emission.categorie,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (onToggleFavori != null)
              Positioned(
                top: 4,
                right: 4,
                child: Material(
                  color: Colors.black38,
                  shape: const CircleBorder(),
                  child: IconButton(
                    iconSize: 18,
                    constraints:
                        const BoxConstraints.tightFor(width: 32, height: 32),
                    padding: EdgeInsets.zero,
                    tooltip:
                        estFavori ? 'Retirer des favoris' : 'Ajouter aux favoris',
                    icon: Icon(
                      estFavori ? Icons.favorite : Icons.favorite_border,
                      color: estFavori ? Colors.redAccent : Colors.white,
                    ),
                    onPressed: onToggleFavori,
                  ),
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                emission.nom,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textePrincipal,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.radio, size: 13, color: AppTheme.violet),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      emission.chaine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.texteSecondaire,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _contenuListe() {
    return Row(
      children: [
        Hero(
          tag: heroTag(emission, suffix: heroSuffix),
          child: Image.asset(
            emission.cheminImage,
            width: 112,
            height: 88,
            fit: BoxFit.cover,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.violetClair,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    emission.categorie,
                    style: const TextStyle(
                      color: AppTheme.violet,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  emission.nom,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textePrincipal,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.radio, size: 13, color: AppTheme.violet),
                    const SizedBox(width: 5),
                    Text(
                      emission.chaine,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.texteSecondaire,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (onToggleFavori != null)
          IconButton(
            tooltip: estFavori ? 'Retirer des favoris' : 'Ajouter aux favoris',
            icon: Icon(
              estFavori ? Icons.favorite : Icons.favorite_border,
              color: estFavori ? Colors.redAccent : AppTheme.texteSecondaire,
            ),
            onPressed: onToggleFavori,
          ),
        const Padding(
          padding: EdgeInsets.only(right: 8),
          child: Icon(Icons.chevron_right, color: AppTheme.texteSecondaire),
        ),
      ],
    );
  }
}
