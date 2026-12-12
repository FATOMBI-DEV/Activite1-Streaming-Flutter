import 'dart:math';

import 'diffusion.dart';
import 'emission.dart';

/// MODÈLE — Service de génération de diffusions aléatoires.
///
/// La génération est « aléatoire » mais DÉTERMINISTE : la graine dépend de
/// l'identifiant de l'émission. On obtient donc toujours les mêmes diffusions
/// pour une émission donnée, ce qui rend le service testable.
class DiffusionService {
  const DiffusionService({this.annee = 2023});

  final int annee;

  List<Diffusion> generer(Emission emission, {int nombre = 5}) {
    final hasard = Random(_graine(emission.id));
    final numeros = List<int>.generate(nombre, (i) => i + 1)..shuffle(hasard);
    return [
      for (final n in numeros)
        Diffusion(
          numero: n,
          date: DateTime(annee, 1 + hasard.nextInt(12), 1 + hasard.nextInt(28)),
          dureeMinutes: 20 + hasard.nextInt(71),
        ),
    ];
  }

  static int _graine(String texte) =>
      texte.codeUnits.fold<int>(7, (h, c) => (h * 31 + c) & 0x7fffffff);
}
