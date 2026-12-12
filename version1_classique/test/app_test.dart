import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streaming_classique/main.dart';

void main() {
  testWidgets('La page d\'accueil affiche le titre, la grille et la navigation',
      (tester) async {
    await tester.pumpWidget(const MonApplication());

    expect(find.text('Vos émissions en streaming'), findsOneWidget);
    expect(find.byType(partieGrilleImage), findsOneWidget);
    expect(find.text('Documentaires'), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);
    expect(find.text('Recherche'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });

  testWidgets('Un tap ouvre AlbumStreaming avec Hero et diffusions',
      (tester) async {
    await tester.pumpWidget(const MonApplication());

    await tester.tap(find.text('Documentaires'));
    await tester.pumpAndSettle();

    expect(find.byType(AlbumStreaming), findsOneWidget);
    expect(find.textContaining('Diffusion'), findsWidgets);
    expect(find.byIcon(Icons.volume_up), findsWidgets);

    // Lecture simulée d'une diffusion.
    await tester.tap(find.byIcon(Icons.volume_up).first);
    await tester.pump();
    expect(find.textContaining('En lecture : Documentaires'), findsOneWidget);
  });

  testWidgets('Le filtrage par catégorie et la recherche fonctionnent',
      (tester) async {
    await tester.pumpWidget(const MonApplication());

    await tester.tap(find.widgetWithText(ChoiceChip, 'Sport'));
    await tester.pumpAndSettle();
    expect(find.text('Match de Foot'), findsOneWidget);
    expect(find.text('Documentaires'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Toutes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recherche'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'meteo');
    await tester.pumpAndSettle();
    expect(find.text('Streaming Météo'), findsOneWidget);
    expect(find.text('Match de Foot'), findsNothing);
  });
}
