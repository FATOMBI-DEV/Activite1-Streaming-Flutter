import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streaming_mvc/controllers/emission_controller.dart';
import 'package:streaming_mvc/models/emission_repository.dart';
import 'package:streaming_mvc/views/detail_page.dart';
import 'package:streaming_mvc/views/streaming_app.dart';

void main() {
  Future<EmissionController> creerController() async {
    final controller = EmissionController(
      repository: const EmissionRepository(latence: Duration.zero),
    );
    await controller.loadEmissions();
    return controller;
  }

  testWidgets('Accueil -> détail, favori et lecture simulée', (tester) async {
    final controller = await creerController();

    await tester.pumpWidget(StreamingApp(controller: controller));
    expect(find.text('Vos émissions en streaming'), findsOneWidget);
    expect(find.text('Documentaires'), findsOneWidget);

    await tester.tap(find.text('Documentaires'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.textContaining('Diffusion'), findsWidgets);

    // Lecture simulée depuis la page de détail.
    await tester.tap(find.byIcon(Icons.volume_up).first);
    await tester.pump();
    expect(find.textContaining('En lecture : Documentaires'), findsOneWidget);

    // Ajout en favori.
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();
    expect(controller.favoris, hasLength(1));
  });

  testWidgets('Catégories, bascule liste/grille et onglets fonctionnent',
      (tester) async {
    final controller = await creerController();

    await tester.pumpWidget(StreamingApp(controller: controller));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Sport'));
    await tester.pumpAndSettle();
    expect(find.text('Match de Foot'), findsOneWidget);
    expect(find.text('Documentaires'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Toutes'));
    await tester.pumpAndSettle();

    // Bascule en mode liste.
    await tester.tap(find.byIcon(Icons.view_list));
    await tester.pumpAndSettle();
    expect(controller.modeListe, isTrue);

    // Navigation vers l'onglet Recherche.
    await tester.tap(find.text('Recherche'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'enquetes');
    await tester.pumpAndSettle();
    expect(find.text('Enquêtes Criminelles'), findsOneWidget);
    expect(find.text('Match de Foot'), findsNothing);
  });
}
