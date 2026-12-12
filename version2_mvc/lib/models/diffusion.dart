/// MODÈLE — Une diffusion (épisode) d'une émission.
///
/// Classe de données immuable en Dart pur : aucune dépendance à Flutter.
class Diffusion {
  const Diffusion({
    required this.numero,
    required this.date,
    required this.dureeMinutes,
  })  : assert(numero > 0, 'Le numéro de diffusion doit être positif'),
        assert(dureeMinutes > 0, 'La durée doit être positive');

  final int numero;
  final DateTime date;
  final int dureeMinutes;

  String get titre => 'Diffusion $numero';

  /// Date au format AAAA-MM-JJ.
  String get dateFormatee {
    final mois = date.month.toString().padLeft(2, '0');
    final jour = date.day.toString().padLeft(2, '0');
    return '${date.year}-$mois-$jour';
  }

  /// Durée lisible : « 42 min » ou « 1 h 05 ».
  String get dureeFormatee {
    final h = dureeMinutes ~/ 60;
    final m = dureeMinutes % 60;
    return h > 0 ? '$h h ${m.toString().padLeft(2, '0')}' : '$m min';
  }

  @override
  bool operator ==(Object other) =>
      other is Diffusion &&
      other.numero == numero &&
      other.date == date &&
      other.dureeMinutes == dureeMinutes;

  @override
  int get hashCode => Object.hash(numero, date, dureeMinutes);
}
