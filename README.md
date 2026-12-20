# 📚 CodeLibrary

Application Flutter de gestion d’extraits de code pour les étudiants et les développeurs.

**ENIAD Berkane · Projet académique GINF · Année universitaire 2026–2027**

## Démarrage rapide

La cible de référence est Android. L’environnement de développement utilisé comprend Flutter 3.50.0 stable, Dart 3.14.0 fourni avec Flutter, le SDK Android 36 et un émulateur Pixel 8 sous Android 16. Le projet utilise Gradle 9.5.0, Android Gradle Plugin 9.3.1 et Kotlin 2.4.20.

Installer Flutter et les outils Android, puis créer un appareil virtuel dans Android Studio ou connecter un téléphone avec le débogage USB activé. Le premier téléchargement des dépendances Flutter et Gradle nécessite une connexion Internet.

```bash
git clone https://github.com/fatimaezzahraeelouardy-cyber/CodeLibrary.git CodeLibrary
cd CodeLibrary
flutter doctor
flutter pub get
flutter devices
```

Avec un seul appareil cible, lancer `flutter run`. Si plusieurs appareils sont disponibles, utiliser l’identifiant Android affiché par `flutter devices`. La commande suivante cible `emulator-5554`.

```bash
flutter run -d emulator-5554
```

Pour générer un APK de développement, exécuter `flutter build apk --debug`. Le résultat se trouve dans `build/app/outputs/flutter-apk/app-debug.apk`. Cette version est destinée aux essais. La configuration de signature de production reste à préparer avant publication.

## Première utilisation

- **Continuer en invité** ouvre immédiatement une bibliothèque temporaire avec cinq exemples. Les changements disparaissent à la déconnexion ou à l’arrêt du processus. Exporter les fragments avant de quitter pour les conserver.
- **Créer un compte local** demande un nom, une adresse e-mail et un mot de passe d’au moins huit caractères. Chaque nouveau compte commence avec les mêmes cinq exemples. Utiliser ensuite **Se connecter** sur le même appareil.
- **Profil** permet de renommer le profil, de consulter les statistiques, de rouvrir les dix derniers fragments consultés et de se déconnecter.

Les anciennes connexions simulées ne créaient aucun compte permanent. À la première utilisation de cette version, créer un compte ou choisir le mode invité.

## Utiliser la bibliothèque

| Écran | Actions |
|---|---|
| Accueil | Consulter les nombres de fragments, de favoris et de langages. Choisir un langage ou une catégorie pour ouvrir la liste filtrée. |
| Fragments | Rechercher par titre, langage, catégorie ou tag. Combiner les listes de langage et de catégorie. Réinitialiser avec l’icône en haut à droite. |
| Nouveau | Saisir un titre, un langage, une catégorie et le code. La description et les tags séparés par des virgules sont facultatifs. |
| Détail | Lire le code coloré, sélectionner ou copier le texte, partager via le menu système, modifier ou supprimer après confirmation. |
| Favoris | Ajouter ou retirer une étoile depuis une carte ou le détail. La suppression du fragment retire aussi son favori et sa référence dans l’historique. |
| Quiz | Répondre à sept questions, lire les explications, consulter le score et recommencer. |
| Paramètres | Changer le thème, accéder au profil, exporter ou restaurer la bibliothèque et se déconnecter. |

La recherche ignore les majuscules et les espaces en début et fin de requête. Les filtres correspondent au langage et à la catégorie exacts. Ils restent propres à la liste ouverte. Un retour par **Accueil → Fragments** affiche toute la bibliothèque.

Le titre, le langage, la catégorie et le code doivent contenir du texte. Les identifiants sont uniques. Les espaces et l’indentation du code sont préservés. La coloration utilise des règles simples, notamment pour les commentaires Python, SQL et Dart. Aucun code enregistré n’est exécuté.

## Données et sauvegardes

Les comptes sont locaux à l’installation. Hive CE conserve le profil, les fragments, les favoris et l’historique. Les mots de passe sont vérifiés avec Argon2id via `hashlib`. L’adresse sert d’identifiant local. Il n’y a ni vérification par e-mail, ni récupération de mot de passe, ni synchronisation distante. La progression du quiz et le thème sont propres à la session.

La bibliothèque et ses exports JSON sont stockés en clair. Éviter d’y enregistrer des secrets. La désinstallation ou l’effacement des données de l’application peut supprimer les comptes et les bibliothèques.

1. Ouvrir **Paramètres → Exporter la bibliothèque** et choisir où enregistrer `CodeLibrary.json`. Le fichier contient les fragments et les favoris. Il exclut les comptes, les mots de passe et l’historique.
2. Pour transférer des données, ouvrir la session cible et choisir **Restaurer une sauvegarde**.
3. Vérifier les quantités affichées. La confirmation remplace les fragments et les favoris actuels et vide l’historique. Exporter la bibliothèque actuelle avant de la remplacer. Un fichier invalide ou une annulation laisse les données en place.

Le bouton **Partager** du détail transmet uniquement le titre, le langage et le code du fragment choisi.

## Architecture

Flutter, Dart, Material 3 et Provider structurent l’application. Le point d’entrée initialise le stockage. Un changement de session recrée la navigation et les gestionnaires des fragments, du thème et du quiz.

| Emplacement | Responsabilité |
|---|---|
| `lib/main.dart` | Initialisation de Hive CE, injection des gestionnaires, interface en français et thèmes. |
| `lib/data/` | Exemples de code et questions du quiz. |
| `lib/models/` | Modèles des extraits, profils et questions. Format JSON versionné de la bibliothèque. |
| `lib/providers/` | `UserProvider`, `SnippetProvider`, `ThemeProvider` et `QuizProvider` utilisent `ChangeNotifier`. |
| `lib/screens/` | Connexion, accueil, liste, détail, formulaire, favoris, profil, paramètres et quiz. |
| `lib/widgets/` | Composants réutilisables des cartes, des boutons et du lecteur de code. |
| `lib/theme/` et `lib/utils/` | Styles clair et sombre, coloration syntaxique. |

## Validation

```bash
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed lib test
```

- `test/library_test.dart` vérifie les règles des fragments, les filtres, les favoris, l’historique, le format de sauvegarde, la coloration et le quiz.
- `test/session_test.dart` vérifie l’isolation des sessions, le contrôle du mot de passe et la réouverture d’une base temporaire.
- `test/widget_test.dart` vérifie les parcours d’interface, la validation, la copie, le changement de thème et le quiz en paysage.

Pour un contrôle manuel, ouvrir **Algorithmes** et vérifier que **Tri de liste** et **FizzBuzz** apparaissent. Choisir **Python** dans le filtre de langage doit donner zéro résultat. Réinitialiser, créer un fragment et l’ajouter aux favoris. Avec un compte local, fermer l’application et se reconnecter pour vérifier sa conservation. Tester enfin une restauration dans une session invitée afin de préserver la bibliothèque personnelle.
