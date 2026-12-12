import 'emission.dart';

/// MODÈLE — Source de données des émissions (données simulées).
///
/// Pour brancher une vraie API, il suffit de modifier [fetchAll] : ni le
/// contrôleur ni les vues n'ont à changer.
class EmissionRepository {
  const EmissionRepository({
    this.latence = const Duration(milliseconds: 350),
  });

  /// Latence réseau simulée (mettre `Duration.zero` dans les tests).
  final Duration latence;

  Future<List<Emission>> fetchAll() async {
    if (latence > Duration.zero) {
      await Future<void>.delayed(latence);
    }
    return _catalogue;
  }

  static const List<Emission> _catalogue = [
    Emission(
      id: 'documentaires',
      nom: 'Documentaires',
      chaine: 'Radio 4',
      cheminImage: 'assets/images/documentaires.jpg',
      categorie: 'Culture',
    ),
    Emission(
      id: 'mode',
      nom: 'Tendances Mode',
      chaine: 'Radio 3',
      cheminImage: 'assets/images/mode.jpg',
      categorie: 'Lifestyle',
    ),
    Emission(
      id: 'enquetes',
      nom: 'Enquêtes Criminelles',
      chaine: 'Radio 2',
      cheminImage: 'assets/images/enquetes.jpg',
      categorie: 'Société',
    ),
    Emission(
      id: 'foot',
      nom: 'Match de Foot',
      chaine: 'Radio 5',
      cheminImage: 'assets/images/foot.jpg',
      categorie: 'Sport',
    ),
    Emission(
      id: 'meteo',
      nom: 'Streaming Météo',
      chaine: 'Radio 1',
      cheminImage: 'assets/images/meteo.jpg',
      categorie: 'Information',
    ),
    Emission(
      id: 'news',
      nom: 'Que des news',
      chaine: 'Radio 4',
      cheminImage: 'assets/images/news.jpg',
      categorie: 'Information',
    ),
  ];
}
