# Activité n°1 — Version 1 : Classique

Application Flutter d'émissions de streaming avec grille réactive (`responsive_grid`), navigation vers les détails, animation `Hero`, filtrage par catégorie, recherche en direct, favoris, bascule grille/liste et mini-lecteur simulé.

## Structure du code (`lib/main.dart`)

| Classe | Type | Rôle |
|---|---|---|
| `MonApplication` | `StatelessWidget` | Point d'entrée (`MaterialApp`, thème ambre/violet), page d'accueil `MapremierePage` |
| `MapremierePage` | `StatefulWidget` | `Scaffold` : AppBar ambre (recherche, titre, bascule grille/liste), onglets Accueil / Recherche / Profil (`BottomNavigationBar`), filtrage par catégorie |
| `IdentificationStreaming` | `StatelessWidget` | Carte réutilisable (image `Hero`, badge catégorie, nom, chaîne radio, bouton favori) + navigation au tap vers `AlbumStreaming` |
| `partieGrilleImage` | `StatelessWidget` | Grille réactive (`ResponsiveGridList`) centrée verticalement |
| `AlbumStreaming` | `StatelessWidget` | Page de détail : image `Hero` avec dégradé de lisibilité, bandeau violet (titre, chaîne, nombre de diffusions), 5 diffusions aléatoires (date, durée, bouton volume interactif + mini-lecteur) |

## Exécuter et tester

Prérequis : Flutter 3.19+ (Dart 3.3+).

```bash
flutter pub get      # installe les dépendances (dont responsive_grid)
flutter run          # lance l'application sur émulateur ou appareil
flutter test         # exécute les tests widget (test/app_test.dart)
flutter analyze      # vérification statique du code
```

Les couvertures visuelles sont stockées dans `assets/images/` et déclarées dans `pubspec.yaml`.
