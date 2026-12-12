# Activité n°1 — Version 2 : Architecture MVC

Application Flutter d'émissions de streaming organisée rigoureusement selon le modèle **Modèle – Vue – Contrôleur (MVC)**.

Fonctionnalités incluses :
- Grille réactive (`responsive_grid`) et mode liste horizontal à la demande ;
- Navigation vers l'écran de détail avec transition `Hero` ;
- Génération aléatoire mais déterministe de diffusions (date, durée, écoute simulée) ;
- Filtrage par catégorie, recherche insensible à la casse et aux accents, gestion des favoris et mini-lecteur synchronisé.

![Schéma MVC](docs/schema_mvc.png)

## 1. Répartition des responsabilités

| Couche | Dossier | Responsabilité | Interdit |
|---|---|---|---|
| **Modèle** | `lib/models/` | Données immuables et règles métier en Dart pur : `Emission` (`correspond()`), `Diffusion` (`dateFormatee`, `dureeFormatee`), `DiffusionService` (génération déterministe), `EmissionRepository` (source simulée injectable) | Aucun import de `flutter/material.dart`, ni `BuildContext`, ni `setState` |
| **Contrôleur** | `lib/controllers/` | `EmissionController` (`ChangeNotifier`) : `loadEmissions()`, `getEmissions()`, `onEmissionSelected()`, `diffusionsPour()`, `rechercher()`, `selectionnerCategorie()`, `toggleFavori()`, `changerOnglet()`, `basculerMode()`, `basculerLecture()`. Lit/modifie le modèle et appelle `notifyListeners()` | Aucun widget, aucun `BuildContext`, aucun `Navigator` |
| **Vue** | `lib/views/` | Affichage pur : `StreamingApp`, `HomePage`, `GrilleEmissions`, `CarteEmission`, `DetailPage`, `OngletRecherche`, `OngletProfil`, `BarreCategories`, `MiniLecteur`, `AppRouter`, `AppTheme`. Les interactions remontent au contrôleur via callbacks | Aucune logique métier, aucun accès direct au repository |

### Flux d'une interaction (exemple : tap sur une carte)
1. `CarteEmission` déclenche son callback `onTap` (la carte ignore le comportement de navigation).
2. `AppRouter.versDetail` demande au contrôleur `onEmissionSelected(emission)` et `diffusionsPour(emission)`.
3. Le contrôleur interroge le modèle (`DiffusionService`) et met le résultat en cache.
4. Le routeur (`AppRouter`, côté Vue) pousse `DetailPage`, qui affiche les données reçues par constructeur.
5. Toute action (favori, lecture audio, recherche, catégorie) passe par le contrôleur → `notifyListeners()` → `ListenableBuilder` reconstruit la vue.

## 2. Arborescence

```text
lib/
├── main.dart                         # Point d'assemblage : crée le contrôleur et lance l'app
├── models/                           # Couche Modèle (Dart pur)
│   ├── emission.dart
│   ├── diffusion.dart
│   ├── diffusion_service.dart
│   └── emission_repository.dart
├── controllers/                      # Couche Contrôleur
│   └── emission_controller.dart
└── views/                            # Couche Vue (widgets Flutter uniquement)
    ├── streaming_app.dart
    ├── home_page.dart
    ├── grille_emissions.dart
    ├── carte_emission.dart
    ├── detail_page.dart
    ├── onglet_recherche.dart
    ├── onglet_profil.dart
    ├── app_router.dart               # Seul point d'appel à Navigator
    ├── theme/
    │   └── app_theme.dart
    └── widgets/
        ├── barre_categories.dart
        └── mini_lecteur.dart
test/
├── emission_controller_test.dart     # Tests unitaires (modèle + contrôleur)
└── app_test.dart                     # Tests widget (navigation, catégories, recherche, lecture)
```

## 3. Exécuter et tester

Prérequis : Flutter 3.19+ (Dart 3.3+).

```bash
flutter pub get      # installe responsive_grid et les dépendances
flutter run          # lance l'application sur émulateur ou appareil
flutter test         # exécute l'ensemble des tests unitaires et widgets
flutter analyze      # analyse statique du code
```

## 4. Choix de conception

* **`ChangeNotifier` + `ListenableBuilder`** : natif dans Flutter, sans dépendance externe, léger et directement testable.
* **Injection par constructeur** : `EmissionController` accepte `EmissionRepository` et `DiffusionService`, permettant de simuler une latence zéro dans les tests ou de brancher une API HTTP sans toucher aux vues.
* **Diffusions déterministes** : graine dérivée de `emission.id` → stables entre deux ouvertures et vérifiables par tests unitaires.
* **Navigation isolée dans `AppRouter`** : respect strict de la règle MVC interdisant au contrôleur d'appeler `Navigator`.

## 5. Schéma des échanges entre les trois couches

```mermaid
flowchart LR
  V["VUE<br/>HomePage · Grille · Carte · Détail · Widgets"] -- "1. onTap / saisie / filtre" --> C["CONTRÔLEUR<br/>EmissionController"]
  C -- "2. lit / filtre / génère" --> M["MODÈLE<br/>Emission · Diffusion · Service · Repository"]
  M -- "3. données & règles métier" --> C
  C -- "4. notifyListeners()" --> V
```
