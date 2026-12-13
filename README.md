# 📚 CodeLibrary

### Application mobile de gestion et d'organisation des extraits de code

**Projet académique Flutter — ENIAD Berkane**  
Année universitaire : 2026–2027

---

## 1. Présentation du projet

**CodeLibrary** est une application mobile développée avec Flutter et Dart. Elle permet aux étudiants et aux développeurs de centraliser, organiser et retrouver facilement leurs extraits de code réutilisables.

L'application offre un espace personnel dans lequel l'utilisateur peut enregistrer des exemples de code provenant de différents langages de programmation, les classer par catégories et les retrouver rapidement grâce à la recherche et aux filtres.

## 2. Objectifs du projet

Les principaux objectifs de CodeLibrary sont :

- Faciliter la gestion des extraits de code.
- Organiser les codes par langage et catégorie.
- Simplifier la recherche d'un extrait.
- Permettre la modification et la suppression des extraits.
- Identifier rapidement les extraits importants grâce aux favoris.
- Copier facilement le code dans le presse-papiers.

## 3. Fonctionnalités principales

| Fonctionnalité | Description |
|---|---|
| Accueil | Présentation des statistiques et catégories |
| Gestion des extraits | Ajouter, consulter, modifier et supprimer |
| Recherche | Rechercher par titre, langage ou catégorie |
| Filtres | Filtrer par langage et catégorie |
| Favoris | Ajouter ou retirer des extraits des favoris |
| Copie du code | Copier un extrait dans le presse-papiers |
| Tags | Ajouter des mots-clés aux extraits |
| Validation | Vérifier les champs obligatoires |

## 4. Technologies utilisées

- **Flutter** : framework de développement multiplateforme.
- **Dart** : langage de programmation.
- **Provider** : gestion de l'état de l'application.
- **ChangeNotifier** : notification des changements de données.
- **Material Design 3** : conception de l'interface utilisateur.

## 5. Architecture du projet

```text
codelibrary/
│
├── lib/
│   ├── main.dart
│   │
│   ├── models/
│   │   ├── snippet.dart
│   │   └── favorite.dart
│   │
│   ├── data/
│   │   └── sample_snippets.dart
│   │
│   ├── providers/
│   │   └── snippet_provider.dart
│   │
│   ├── screens/
│   │   ├── main_screen.dart
│   │   ├── home_screen.dart
│   │   ├── snippets_screen.dart
│   │   ├── favorites_screen.dart
│   │   ├── snippet_detail_screen.dart
│   │   └── snippet_form_screen.dart
│   │
│   └── widgets/
│       ├── snippet_card.dart
│       ├── favorite_button.dart
│       ├── search_bar.dart
│       ├── language_badge.dart
│       ├── category_badge.dart
│       ├── snippet_code_view.dart
│       ├── copy_button.dart
│       └── empty_state.dart
│
├── test/
│   └── widget_test.dart
│
├── pubspec.yaml
└── README.md
```

## 6. Gestion de l'état

L'application utilise le package **Provider** pour centraliser la gestion des données.

La classe `SnippetProvider` hérite de `ChangeNotifier` et assure :

- La gestion de la liste des extraits.
- L'ajout, la modification et la suppression.
- La gestion des favoris sans doublons.
- La recherche et le filtrage.
- La mise à jour automatique de l'interface avec `notifyListeners()`.

Les données sont actuellement conservées en mémoire pendant l'exécution de l'application.

## 7. Installation et configuration

### Prérequis

Avant de commencer, il faut installer :

- Flutter SDK.
- Dart SDK.
- Android Studio ou Visual Studio Code.
- Un émulateur Android ou un appareil physique.

### Étape 1 : Cloner le projet

```bash
git clone URL_DU_DEPOT
cd codelibrary
```

Remplacer `URL_DU_DEPOT` par l'adresse réelle du dépôt Git.

### Étape 2 : Installer les dépendances

```bash
flutter pub get
```

### Étape 3 : Vérifier le projet

```bash
flutter doctor
flutter analyze
```

### Étape 4 : Exécuter l'application

```bash
flutter run
```

## 8. Utilisation de l'application

1. Ouvrir l'application CodeLibrary.
2. Consulter les statistiques et les catégories depuis l'accueil.
3. Accéder à la section « Extraits ».
4. Rechercher un extrait ou appliquer un filtre.
5. Ajouter un nouvel extrait avec son titre, son langage, sa catégorie et son code.
6. Ouvrir un extrait pour consulter ses détails.
7. Copier le code ou ajouter l'extrait aux favoris.
8. Modifier ou supprimer un extrait selon les besoins.

## 9. Règles de gestion

- Un extrait doit obligatoirement avoir un titre et un code.
- Un extrait ne peut pas être ajouté deux fois avec le même identifiant.
- Un favori ne doit pas être enregistré plusieurs fois.
- La recherche ne distingue pas les majuscules des minuscules.
- La suppression d'un extrait entraîne également la suppression de son favori.
- Les extraits sont conservés uniquement pendant l'exécution actuelle de l'application.

## 10. Tests et validation

Les fonctionnalités peuvent être vérifiées avec les commandes suivantes :

```bash
flutter analyze
flutter test
```

Les tests fonctionnels doivent notamment vérifier :

- L'ajout d'un extrait valide.
- Le rejet d'un extrait sans titre ou sans code.
- La modification d'un extrait.
- La suppression d'un extrait.
- La recherche et le filtrage.
- L'ajout et le retrait des favoris.
- La copie du code.

## 11. Perspectives d'amélioration

Plusieurs évolutions peuvent être envisagées :

- Ajouter une base de données locale avec SQLite ou Hive.
- Ajouter la coloration syntaxique du code.
- Permettre l'exportation des extraits.
- Ajouter une authentification utilisateur.
- Synchroniser les données avec un serveur distant.
- Ajouter de nouveaux langages de programmation.

## 12. Conclusion

CodeLibrary est une application conçue pour simplifier l'organisation et la réutilisation des extraits de code.

Ce projet permet de mettre en pratique plusieurs notions importantes du développement Flutter, notamment la conception d'interfaces, la navigation entre écrans, la gestion des formulaires et la gestion centralisée de l'état avec Provider et ChangeNotifier.

---

**Projet académique — ENIAD Berkane**  
**Année universitaire 2026–2027**