import 'package:flutter_test/flutter_test.dart';
import 'package:streaming_mvc/controllers/emission_controller.dart';
import 'package:streaming_mvc/models/diffusion_service.dart';
import 'package:streaming_mvc/models/emission_repository.dart';

void main() {
  late EmissionController controller;

  setUp(() async {
    controller = EmissionController(
      repository: const EmissionRepository(latence: Duration.zero),
    );
    await controller.loadEmissions();
  });

  test('loadEmissions charge les 6 émissions', () {
    expect(controller.isLoading, isFalse);
    expect(controller.getEmissions(), hasLength(6));
    expect(
      controller.categoriesDisponibles,
      containsAll(['Toutes', 'Culture', 'Sport', 'Information']),
    );
  });

  test('rechercher ignore la casse et les accents', () {
    controller.rechercher('ENQUETES');
    expect(controller.emissionsFiltrees.single.nom, 'Enquêtes Criminelles');
    controller.rechercher('radio 4');
    expect(controller.emissionsFiltrees, hasLength(2));
    controller.rechercher('');
    expect(controller.emissionsFiltrees, hasLength(6));
  });

  test('selectionnerCategorie filtre accueil et recherche', () {
    controller.selectionnerCategorie('Sport');
    expect(controller.emissionsAccueil.single.nom, 'Match de Foot');
    controller.selectionnerCategorie('Information');
    expect(controller.emissionsAccueil, hasLength(2));
    controller.selectionnerCategorie('Toutes');
    expect(controller.emissionsAccueil, hasLength(6));
  });

  test('onEmissionSelected retourne l\'émission choisie', () {
    final e = controller.getEmissions().first;
    expect(controller.onEmissionSelected(e), e);
    expect(controller.selection, e);
  });

  test('toggleFavori ajoute puis retire un favori et notifie', () {
    final e = controller.getEmissions().first;
    var notifications = 0;
    controller.addListener(() => notifications++);

    controller.toggleFavori(e);
    expect(controller.estFavori(e), isTrue);
    controller.toggleFavori(e);
    expect(controller.estFavori(e), isFalse);
    expect(notifications, 2);
  });

  test('basculerLecture et arreterLecture gèrent la diffusion active', () {
    final e = controller.getEmissions().first;
    final d = controller.diffusionsPour(e).first;

    expect(controller.basculerLecture(e, d), isTrue);
    expect(controller.estEnLecture(e, d), isTrue);
    expect(controller.emissionEnLecture, e);
    expect(controller.diffusionEnLecture, d);

    expect(controller.basculerLecture(e, d), isFalse);
    expect(controller.estEnLecture(e, d), isFalse);

    controller.basculerLecture(e, d);
    controller.arreterLecture();
    expect(controller.diffusionEnLecture, isNull);
  });

  test('les diffusions sont stables, valides et mises en cache', () {
    final e = controller.getEmissions().first;
    final a = controller.diffusionsPour(e);
    expect(a, hasLength(5));
    expect(a.map((d) => d.numero).toSet(), {1, 2, 3, 4, 5});
    expect(a.every((d) => d.date.year == 2023 && d.dureeMinutes >= 20), isTrue);
    expect(identical(a, controller.diffusionsPour(e)), isTrue);

    final b = const DiffusionService().generer(e);
    expect(b.map((d) => d.dateFormatee), a.map((d) => d.dateFormatee));
  });
}
