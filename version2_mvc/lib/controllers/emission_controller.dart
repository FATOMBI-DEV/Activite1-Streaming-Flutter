import 'package:flutter/foundation.dart';

import '../models/diffusion.dart';
import '../models/diffusion_service.dart';
import '../models/emission.dart';
import '../models/emission_repository.dart';

/// CONTRÔLEUR — Coordonne la vue et le modèle.
///
/// * Écoute les actions de la vue (méthodes publiques).
/// * Lit / modifie le modèle (repository, service, règles métier).
/// * Notifie la vue des changements (`notifyListeners`).
///
/// Il n'importe AUCUN widget : seulement `foundation.dart` pour
/// [ChangeNotifier]. La navigation reste de la responsabilité de la vue.
class EmissionController extends ChangeNotifier {
  EmissionController({
    EmissionRepository repository = const EmissionRepository(),
    DiffusionService diffusionService = const DiffusionService(),
  })  : _repository = repository,
        _diffusionService = diffusionService;

  final EmissionRepository _repository;
  final DiffusionService _diffusionService;

  // ------------------------------------------------------------------ état
  final List<Emission> _emissions = [];
  final Map<String, List<Diffusion>> _cacheDiffusions = {};
  final Set<String> _idsFavoris = {};
  bool _chargement = false;
  String _requete = '';
  String _categorieSelectionnee = 'Toutes';
  int _ongletActif = 0;
  bool _modeListe = false;
  Emission? _selection;
  Emission? _emissionEnLecture;
  Diffusion? _diffusionEnLecture;

  // ----------------------------------------------------------- lecture état
  bool get isLoading => _chargement;
  int get ongletActif => _ongletActif;
  String get requete => _requete;
  String get categorieSelectionnee => _categorieSelectionnee;
  bool get modeListe => _modeListe;
  Emission? get selection => _selection;
  Emission? get emissionEnLecture => _emissionEnLecture;
  Diffusion? get diffusionEnLecture => _diffusionEnLecture;

  /// Copie non modifiable du catalogue complet.
  List<Emission> getEmissions() => List.unmodifiable(_emissions);

  /// Catégories uniques disponibles dans le catalogue, précédées de « Toutes ».
  List<String> get categoriesDisponibles {
    final vues = <String>{'Toutes'};
    for (final e in _emissions) {
      vues.add(e.categorie);
    }
    return List.unmodifiable(vues);
  }

  /// Émissions affichées sur l'accueil (filtrées par catégorie active).
  List<Emission> get emissionsAccueil => _emissions
      .where((e) => e.correspond('', categorieFiltre: _categorieSelectionnee))
      .toList(growable: false);

  /// Émissions correspondant à la recherche et à la catégorie en cours.
  List<Emission> get emissionsFiltrees => _emissions
      .where(
        (e) => e.correspond(_requete, categorieFiltre: _categorieSelectionnee),
      )
      .toList(growable: false);

  List<Emission> get favoris =>
      _emissions.where((e) => _idsFavoris.contains(e.id)).toList();

  // --------------------------------------------------------------- actions
  /// Charge (ou recharge) le catalogue depuis le repository.
  Future<void> loadEmissions() async {
    _chargement = true;
    notifyListeners();
    try {
      final resultat = await _repository.fetchAll();
      _emissions
        ..clear()
        ..addAll(resultat);
    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  /// Appelée quand l'utilisateur choisit une émission. Retourne l'émission pour
  /// que la vue puisse naviguer (le contrôleur, lui, ne navigue pas).
  Emission onEmissionSelected(Emission emission) {
    _selection = emission;
    return emission;
  }

  /// Diffusions d'une émission (générées une seule fois puis mises en cache).
  List<Diffusion> diffusionsPour(Emission emission) =>
      _cacheDiffusions.putIfAbsent(
        emission.id,
        () => List.unmodifiable(_diffusionService.generer(emission)),
      );

  void rechercher(String texte) {
    if (texte == _requete) return;
    _requete = texte;
    notifyListeners();
  }

  void selectionnerCategorie(String categorie) {
    if (categorie == _categorieSelectionnee) return;
    _categorieSelectionnee = categorie;
    notifyListeners();
  }

  void changerOnglet(int index) {
    if (index == _ongletActif) return;
    _ongletActif = index;
    notifyListeners();
  }

  void basculerMode() {
    _modeListe = !_modeListe;
    notifyListeners();
  }

  bool estFavori(Emission emission) => _idsFavoris.contains(emission.id);

  void toggleFavori(Emission emission) {
    if (!_idsFavoris.add(emission.id)) _idsFavoris.remove(emission.id);
    notifyListeners();
  }

  bool estEnLecture(Emission emission, Diffusion diffusion) =>
      _emissionEnLecture == emission && _diffusionEnLecture == diffusion;

  /// Démarre ou met en pause la lecture simulée d'une diffusion.
  /// Retourne `true` si la lecture vient de démarrer, `false` si arrêtée.
  bool basculerLecture(Emission emission, Diffusion diffusion) {
    if (estEnLecture(emission, diffusion)) {
      _emissionEnLecture = null;
      _diffusionEnLecture = null;
      notifyListeners();
      return false;
    }
    _emissionEnLecture = emission;
    _diffusionEnLecture = diffusion;
    notifyListeners();
    return true;
  }

  void arreterLecture() {
    if (_diffusionEnLecture == null) return;
    _emissionEnLecture = null;
    _diffusionEnLecture = null;
    notifyListeners();
  }
}
