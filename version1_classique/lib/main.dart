import 'dart:math';

import 'package:flutter/material.dart';
import 'package:responsive_grid/responsive_grid.dart';

// =============================================================================
// Palette de couleurs et constantes visuelles de l'application
// =============================================================================

const Color _violetPrincipal = Color(0xFF512DA8);
const Color _violetFonce = Color(0xFF3F1D8C);
const Color _violetClair = Color(0xFFEDE7F6);
const Color _ambreAppBar = Colors.amber;
const Color _fondPage = Color(0xFFF6F6FA);
const Color _textePrincipal = Color(0xFF1A1A2E);
const Color _texteSecondaire = Color(0xFF6B7280);

/// Point d'entrée principal de l'application Flutter.
void main() => runApp(const MonApplication());

// =============================================================================
// 1. MonApplication — Configuration globale de l'application
// =============================================================================

/// Widget racine de l'application.
/// Hérite de [StatelessWidget] et initialise [MaterialApp] avec le thème
/// global et la page d'accueil [MapremierePage].
class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Émissions en streaming',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _violetPrincipal,
          primary: _violetPrincipal,
        ),
        scaffoldBackgroundColor: _fondPage,
        appBarTheme: const AppBarTheme(
          backgroundColor: _ambreAppBar,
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
      ),
      home: const MapremierePage(),
    );
  }
}

// =============================================================================
// Modèle de données interne (catalogue et diffusions)
// =============================================================================

/// Représente une émission de streaming dans le catalogue de démonstration.
class DonneeEmission {
  const DonneeEmission({
    required this.tag,
    required this.image,
    required this.nom,
    required this.chaine,
    required this.categorie,
  });

  final String tag;
  final String image;
  final String nom;
  final String chaine;
  final String categorie;
}

/// Catalogue des 6 émissions affichées dans la grille d'accueil.
const List<DonneeEmission> _catalogueEmissions = [
  DonneeEmission(
    tag: 'Streaming Documentaires',
    image: 'assets/images/documentaires.jpg',
    nom: 'Documentaires',
    chaine: 'Radio 4',
    categorie: 'Culture',
  ),
  DonneeEmission(
    tag: 'Streaming Mode',
    image: 'assets/images/mode.jpg',
    nom: 'Tendances Mode',
    chaine: 'Radio 3',
    categorie: 'Lifestyle',
  ),
  DonneeEmission(
    tag: 'Streaming Enquêtes',
    image: 'assets/images/enquetes.jpg',
    nom: 'Enquêtes Criminelles',
    chaine: 'Radio 2',
    categorie: 'Société',
  ),
  DonneeEmission(
    tag: 'Streaming Foot',
    image: 'assets/images/foot.jpg',
    nom: 'Match de Foot',
    chaine: 'Radio 5',
    categorie: 'Sport',
  ),
  DonneeEmission(
    tag: 'Streaming Météo',
    image: 'assets/images/meteo.jpg',
    nom: 'Streaming Météo',
    chaine: 'Radio 1',
    categorie: 'Information',
  ),
  DonneeEmission(
    tag: 'Streaming News',
    image: 'assets/images/news.jpg',
    nom: 'Que des news',
    chaine: 'Radio 4',
    categorie: 'Information',
  ),
];

/// Liste des catégories disponibles pour le filtrage.
const List<String> _categories = [
  'Toutes',
  'Culture',
  'Lifestyle',
  'Société',
  'Sport',
  'Information',
];

// =============================================================================
// 2. MapremierePage — Page d'accueil principale (AppBar, Grille, Navigation)
// =============================================================================

/// Écran principal de l'application.
/// Gère l'onglet actif (Accueil / Recherche / Profil), le basculement entre
/// l'affichage en grille et en liste, le filtrage par catégorie et les favoris.
class MapremierePage extends StatefulWidget {
  const MapremierePage({super.key});

  @override
  State<MapremierePage> createState() => _EtatMapremierePage();
}

class _EtatMapremierePage extends State<MapremierePage> {
  int _indexOnglet = 0;
  bool _modeListe = false;
  String _categorieSelectionnee = 'Toutes';
  String _requeteRecherche = '';
  final Set<String> _tagsFavoris = <String>{};
  final TextEditingController _champRecherche = TextEditingController();

  @override
  void dispose() {
    _champRecherche.dispose();
    super.dispose();
  }

  /// Normalise une chaîne (minuscules + suppression des accents) pour la recherche.
  static String _normaliser(String texte) {
    const accents = {
      'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
      'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u',
      'ç': 'c',
    };
    final buffer = StringBuffer();
    for (final rune in texte.toLowerCase().runes) {
      final c = String.fromCharCode(rune);
      buffer.write(accents[c] ?? c);
    }
    return buffer.toString();
  }

  /// Retourne les émissions filtrées selon la catégorie et la requête active.
  List<DonneeEmission> get _emissionsFiltrees {
    final q = _normaliser(_requeteRecherche.trim());
    return _catalogueEmissions.where((e) {
      final matchCategorie = _categorieSelectionnee == 'Toutes' ||
          e.categorie == _categorieSelectionnee;
      if (!matchCategorie) return false;
      if (q.isEmpty) return true;
      return _normaliser(e.nom).contains(q) ||
          _normaliser(e.chaine).contains(q) ||
          _normaliser(e.categorie).contains(q);
    }).toList();
  }

  void _basculerFavori(String tag) {
    setState(() {
      if (!_tagsFavoris.add(tag)) {
        _tagsFavoris.remove(tag);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const titresOnglets = [
      'Vos émissions en streaming',
      'Rechercher une émission',
      'Mon profil',
    ];

    return Scaffold(
      // --- Barre d'application ambre (recherche, titre, grille/liste) --------
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.search),
          tooltip: 'Rechercher',
          onPressed: () => setState(() => _indexOnglet = 1),
        ),
        title: Text(titresOnglets[_indexOnglet]),
        actions: [
          IconButton(
            icon: Icon(_modeListe ? Icons.grid_view_rounded : Icons.list),
            tooltip: _modeListe ? 'Affichage en grille' : 'Affichage en liste',
            onPressed: () => setState(() => _modeListe = !_modeListe),
          ),
        ],
      ),

      // --- Corps selon l'onglet actif ---------------------------------------
      body: switch (_indexOnglet) {
        0 => _construireAccueil(),
        1 => _construireRecherche(),
        _ => _construireProfil(),
      },

      // --- Barre de navigation inférieure (3 sections) ----------------------
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indexOnglet,
        selectedItemColor: _violetPrincipal,
        unselectedItemColor: _texteSecondaire,
        backgroundColor: Colors.white,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _indexOnglet = index),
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
  }

  /// Corps de l'onglet Accueil : barre de catégories + [partieGrilleImage]
  /// centrée verticalement dans la page.
  Widget _construireAccueil() {
    return Column(
      children: [
        _barreCategories(),
        Expanded(
          child: partieGrilleImage(
            emissions: _emissionsFiltrees,
            modeListe: _modeListe,
            tagsFavoris: _tagsFavoris,
            onToggleFavori: _basculerFavori,
          ),
        ),
      ],
    );
  }

  /// Onglet Recherche : champ de recherche, catégories et résultats en direct.
  Widget _construireRecherche() {
    final resultats = _emissionsFiltrees;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: TextField(
            controller: _champRecherche,
            onChanged: (valeur) => setState(() => _requeteRecherche = valeur),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Nom d\'émission, radio ou thème…',
              prefixIcon: const Icon(Icons.search, color: _violetPrincipal),
              suffixIcon: _requeteRecherche.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Effacer',
                      onPressed: () {
                        _champRecherche.clear();
                        setState(() => _requeteRecherche = '');
                      },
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
                borderSide:
                    const BorderSide(color: _violetPrincipal, width: 1.5),
              ),
            ),
          ),
        ),
        _barreCategories(),
        Expanded(
          child: resultats.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.podcasts,
                          size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 10),
                      const Text(
                        'Aucune émission ne correspond à votre recherche.',
                        style: TextStyle(color: _texteSecondaire),
                      ),
                    ],
                  ),
                )
              : partieGrilleImage(
                  emissions: resultats,
                  modeListe: _modeListe,
                  tagsFavoris: _tagsFavoris,
                  onToggleFavori: _basculerFavori,
                ),
        ),
      ],
    );
  }

  /// Onglet Profil : statistiques d'écoute et liste des émissions favorites.
  Widget _construireProfil() {
    final favoris = _catalogueEmissions
        .where((e) => _tagsFavoris.contains(e.tag))
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_violetPrincipal, _violetFonce],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: _violetPrincipal.withAlpha(60),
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
                  '${_catalogueEmissions.length} émissions disponibles · '
                  '${favoris.length} favori(s)',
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
                    color: _textePrincipal,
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
                      size: 36, color: _texteSecondaire),
                  SizedBox(height: 8),
                  Text(
                    'Aucun favori pour le moment.\nAppuyez sur le cœur d\'une émission pour l\'ajouter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _texteSecondaire, height: 1.4),
                  ),
                ],
              ),
            )
          else
            for (final e in favoris)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IdentificationStreaming(
                  tagStream: '${e.tag}-profil',
                  imageStream: e.image,
                  NomStream: e.nom,
                  ChaineRadio: e.chaine,
                  categorie: e.categorie,
                  modeListe: true,
                  estFavori: true,
                  onToggleFavori: () => _basculerFavori(e.tag),
                ),
              ),
        ],
      ),
    );
  }

  /// Rangée horizontale de puces pour filtrer les émissions par catégorie.
  Widget _barreCategories() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final active = cat == _categorieSelectionnee;
          return ChoiceChip(
            label: Text(cat),
            selected: active,
            showCheckmark: false,
            labelStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? Colors.white : _textePrincipal,
            ),
            selectedColor: _violetPrincipal,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: active ? _violetPrincipal : Colors.grey.shade300,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onSelected: (_) => setState(() => _categorieSelectionnee = cat),
          );
        },
      ),
    );
  }
}

// =============================================================================
// 3. IdentificationStreaming — Carte réutilisable d'une émission
// =============================================================================

/// Widget réutilisable affichant une émission de streaming (image Hero, nom,
/// chaîne radio et navigation vers la page de détail [AlbumStreaming]).
class IdentificationStreaming extends StatelessWidget {
  const IdentificationStreaming({
    super.key,
    required this.tagStream,
    required this.imageStream,
    // ignore: non_constant_identifier_names
    required this.NomStream,
    // ignore: non_constant_identifier_names
    required this.ChaineRadio,
    this.categorie,
    this.modeListe = false,
    this.estFavori = false,
    this.onToggleFavori,
  });

  /// Étiquette unique utilisée pour l'animation [Hero].
  final String tagStream;

  /// Chemin de l'image dans les assets.
  final String imageStream;

  /// Nom de l'émission de streaming.
  // ignore: non_constant_identifier_names
  final String NomStream;

  /// Nom de la chaîne radio associée.
  // ignore: non_constant_identifier_names
  final String ChaineRadio;

  /// Catégorie thématique optionnelle affichée en badge discret.
  final String? categorie;

  /// Affiche la carte en format horizontal lorsqu'on passe en mode liste.
  final bool modeListe;

  /// Indique si l'émission est marquée en favori.
  final bool estFavori;

  /// Action facultative pour basculer le statut favori.
  final VoidCallback? onToggleFavori;

  void _ouvrirDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AlbumStreaming(
          tagStream: tagStream,
          imageStream: imageStream,
          NomStream: NomStream,
          ChaineRadio: ChaineRadio,
          categorie: categorie,
          initialFavori: estFavori,
          onToggleFavori: onToggleFavori,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(24),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _ouvrirDetail(context),
          child: modeListe ? _contenuListe() : _contenuGrille(),
        ),
      ),
    );
  }

  /// Disposition verticale utilisée dans la grille réactive.
  Widget _contenuGrille() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            Hero(
              tag: tagStream,
              child: Image.asset(
                imageStream,
                height: 128,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            if (categorie != null)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    categorie!,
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
        Container(
          width: double.infinity,
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                NomStream,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: _textePrincipal,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.radio, size: 13, color: _violetPrincipal),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      ChaineRadio,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: _texteSecondaire,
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

  /// Disposition horizontale utilisée lorsque l'utilisateur bascule en mode liste.
  Widget _contenuListe() {
    return Row(
      children: [
        Hero(
          tag: tagStream,
          child: Image.asset(
            imageStream,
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
                if (categorie != null) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _violetClair,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      categorie!,
                      style: const TextStyle(
                        color: _violetPrincipal,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  NomStream,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _textePrincipal,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.radio, size: 13, color: _violetPrincipal),
                    const SizedBox(width: 5),
                    Text(
                      ChaineRadio,
                      style: const TextStyle(
                        fontSize: 13,
                        color: _texteSecondaire,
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
              color: estFavori ? Colors.redAccent : _texteSecondaire,
            ),
            onPressed: onToggleFavori,
          ),
        const Padding(
          padding: EdgeInsets.only(right: 8),
          child: Icon(Icons.chevron_right, color: _texteSecondaire),
        ),
      ],
    );
  }
}

// =============================================================================
// 4. partieGrilleImage — Grille réactive d'émissions (ResponsiveGridList)
// =============================================================================

/// Widget représentant la grille d'émissions réactive via [ResponsiveGridList].
// ignore: camel_case_types
class partieGrilleImage extends StatelessWidget {
  const partieGrilleImage({
    super.key,
    this.emissions = _catalogueEmissions,
    this.modeListe = false,
    this.tagsFavoris = const <String>{},
    this.onToggleFavori,
  });

  final List<DonneeEmission> emissions;
  final bool modeListe;
  final Set<String> tagsFavoris;
  final ValueChanged<String>? onToggleFavori;

  @override
  Widget build(BuildContext context) {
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
                    IdentificationStreaming(
                      tagStream: e.tag,
                      imageStream: e.image,
                      NomStream: e.nom,
                      ChaineRadio: e.chaine,
                      categorie: e.categorie,
                      modeListe: modeListe,
                      estFavori: tagsFavoris.contains(e.tag),
                      onToggleFavori: onToggleFavori == null
                          ? null
                          : () => onToggleFavori!(e.tag),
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

// =============================================================================
// 5. AlbumStreaming — Page de détail d'une émission et liste de diffusions
// =============================================================================

/// Représente un épisode (diffusion) généré pour une émission.
class _Diffusion {
  const _Diffusion({
    required this.numero,
    required this.date,
    required this.dureeMinutes,
  });

  final int numero;
  final DateTime date;
  final int dureeMinutes;

  /// Format lisible AAAA-M-JJ conformément à la maquette de référence.
  String get dateLisible =>
      '${date.year}-${date.month}-${date.day.toString().padLeft(2, '0')}';

  /// Format lisible de durée (ex: "42 min" ou "1 h 15").
  String get dureeLisible {
    final h = dureeMinutes ~/ 60;
    final m = dureeMinutes % 60;
    return h > 0 ? '$h h ${m.toString().padLeft(2, '0')}' : '$m min';
  }
}

/// Page de détail d'une émission de streaming.
/// Hérite de [StatelessWidget] et affiche l'image en [Hero], le bandeau de
/// titre (nom + chaîne radio) et une liste de diffusions aléatoires.
class AlbumStreaming extends StatelessWidget {
  const AlbumStreaming({
    super.key,
    required this.tagStream,
    required this.imageStream,
    // ignore: non_constant_identifier_names
    required this.NomStream,
    // ignore: non_constant_identifier_names
    required this.ChaineRadio,
    this.categorie,
    this.initialFavori = false,
    this.onToggleFavori,
  });

  final String tagStream;
  final String imageStream;
  // ignore: non_constant_identifier_names
  final String NomStream;
  // ignore: non_constant_identifier_names
  final String ChaineRadio;
  final String? categorie;
  final bool initialFavori;
  final VoidCallback? onToggleFavori;

  /// Génère 5 diffusions avec dates et durées aléatoires mais stables par émission.
  List<_Diffusion> _genererDiffusions() {
    final graine = NomStream.codeUnits.fold<int>(
      7,
      (h, c) => (h * 31 + c) & 0x7fffffff,
    );
    final hasard = Random(graine);
    final numeros = List<int>.generate(5, (i) => i + 1)..shuffle(hasard);
    return [
      for (final n in numeros)
        _Diffusion(
          numero: n,
          date: DateTime(2023, 1 + hasard.nextInt(12), 1 + hasard.nextInt(28)),
          dureeMinutes: 20 + hasard.nextInt(71),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final diffusions = _genererDiffusions();
    return _ContenuAlbumStreaming(
      tagStream: tagStream,
      imageStream: imageStream,
      nomStream: NomStream,
      chaineRadio: ChaineRadio,
      categorie: categorie,
      diffusions: diffusions,
      initialFavori: initialFavori,
      onToggleFavori: onToggleFavori,
    );
  }
}

/// Gère les interactions locales de l'écran de détail (favori et lecture audio
/// simulée) tout en gardant [AlbumStreaming] en [StatelessWidget].
class _ContenuAlbumStreaming extends StatefulWidget {
  const _ContenuAlbumStreaming({
    required this.tagStream,
    required this.imageStream,
    required this.nomStream,
    required this.chaineRadio,
    required this.diffusions,
    this.categorie,
    this.initialFavori = false,
    this.onToggleFavori,
  });

  final String tagStream;
  final String imageStream;
  final String nomStream;
  final String chaineRadio;
  final String? categorie;
  final List<_Diffusion> diffusions;
  final bool initialFavori;
  final VoidCallback? onToggleFavori;

  @override
  State<_ContenuAlbumStreaming> createState() => _EtatContenuAlbumStreaming();
}

class _EtatContenuAlbumStreaming extends State<_ContenuAlbumStreaming> {
  late bool _favori = widget.initialFavori;
  int? _numeroEnLecture;

  void _basculerFavori() {
    setState(() => _favori = !_favori);
    widget.onToggleFavori?.call();
  }

  void _basculerLecture(_Diffusion diffusion) {
    final memeEpisode = _numeroEnLecture == diffusion.numero;
    setState(() {
      _numeroEnLecture = memeEpisode ? null : diffusion.numero;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            memeEpisode
                ? 'Lecture de « Diffusion ${diffusion.numero} » mise en pause'
                : 'Lecture de « Diffusion ${diffusion.numero} » (${diffusion.dureeLisible})',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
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
                    _favori ? 'Retirer des favoris' : 'Ajouter aux favoris',
                icon: Icon(
                  _favori ? Icons.favorite : Icons.favorite_border,
                  color: _favori ? Colors.redAccent : Colors.white,
                ),
                onPressed: _basculerFavori,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // --- Image d'en-tête avec animation Hero et dégradé de lisibilité --
          Stack(
            children: [
              Hero(
                tag: widget.tagStream,
                child: Image.asset(
                  widget.imageStream,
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

          // --- Bandeau violet avec titre, chaîne radio et résumé ------------
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_violetPrincipal, _violetFonce],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.nomStream,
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
                    const Icon(Icons.radio, size: 15, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text(
                      widget.categorie == null
                          ? widget.chaineRadio
                          : '${widget.chaineRadio} · ${widget.categorie}',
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
                        '${widget.diffusions.length} diffusions',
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

          // --- Liste des diffusions aléatoires ------------------------------
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              itemCount: widget.diffusions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final d = widget.diffusions[i];
                final enLecture = _numeroEnLecture == d.numero;
                return Container(
                  decoration: BoxDecoration(
                    color: enLecture ? _violetClair : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: enLecture
                          ? _violetPrincipal.withAlpha(110)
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          enLecture
                              ? Icons.pause_circle_filled
                              : Icons.volume_up,
                          color: _violetPrincipal,
                        ),
                        tooltip: enLecture ? 'Mettre en pause' : 'Écouter',
                        onPressed: () => _basculerLecture(d),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Diffusion ${d.numero}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _textePrincipal,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Date: ${d.dateLisible}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: _texteSecondaire,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: enLecture ? Colors.white : _violetClair,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          d.dureeLisible,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _violetPrincipal,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // --- Mini-lecteur audio lorsqu'une diffusion est active -----------
          if (_numeroEnLecture != null)
            Container(
              color: _violetPrincipal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    const Icon(Icons.graphic_eq, color: Colors.amber),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'En lecture : ${widget.nomStream} — Diffusion $_numeroEnLecture',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.stop_circle_outlined,
                          color: Colors.white),
                      tooltip: 'Arrêter la lecture',
                      onPressed: () => setState(() => _numeroEnLecture = null),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
