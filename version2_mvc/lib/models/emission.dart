/// MODÈLE — Une émission de streaming.
///
/// Classe de données immuable en Dart pur : aucune dépendance à Flutter.
class Emission {
  const Emission({
    required this.id,
    required this.nom,
    required this.chaine,
    required this.cheminImage,
    this.categorie = 'Général',
  }) : assert(id != '', "L'identifiant d'une émission ne peut pas être vide");

  /// Identifiant unique (sert aussi de graine pour les diffusions générées).
  final String id;
  final String nom;
  final String chaine;
  final String cheminImage;
  final String categorie;

  /// Règle de gestion : une émission correspond aux critères si sa catégorie
  /// concorde (ou vaut 'Toutes') et si son nom, sa chaîne ou sa catégorie
  /// contient la requête (sans tenir compte de la casse ni des accents).
  bool correspond(String requete, {String categorieFiltre = 'Toutes'}) {
    if (categorieFiltre != 'Toutes' && categorie != categorieFiltre) {
      return false;
    }
    final q = _normaliser(requete.trim());
    if (q.isEmpty) return true;
    return _normaliser(nom).contains(q) ||
        _normaliser(chaine).contains(q) ||
        _normaliser(categorie).contains(q);
  }

  static const Map<String, String> _accents = {
    'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u',
    'ç': 'c',
  };

  static String _normaliser(String texte) {
    final sortie = StringBuffer();
    for (final rune in texte.toLowerCase().runes) {
      final c = String.fromCharCode(rune);
      sortie.write(_accents[c] ?? c);
    }
    return sortie.toString();
  }

  @override
  bool operator ==(Object other) => other is Emission && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Emission($id, $nom, $chaine)';
}
