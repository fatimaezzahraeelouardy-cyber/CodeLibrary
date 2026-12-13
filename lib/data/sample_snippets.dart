import '../models/snippet.dart';

final List<Snippet> sampleSnippets = [
  Snippet(
    id: '1',
    title: 'Tri d une liste',
    language: 'Dart',
    category: 'Algorithmes',
    code: '''
void main() {
  List<int> nombres = [5, 2, 8, 1, 3];

  nombres.sort();

  print(nombres);
}
''',
    description: 'Permet de trier une liste de nombres.',
    tags: ['tri', 'liste', 'algorithme'],
  ),

  Snippet(
    id: '2',
    title: 'Connexion JDBC',
    language: 'Java',
    category: 'Base de données',
    code: '''
Connection connection = DriverManager.getConnection(
  "jdbc:mysql://localhost:3306/test",
  "root",
  "password"
);
''',
    description: 'Exemple de connexion Java à MySQL.',
    tags: ['java', 'jdbc', 'mysql'],
  ),

  Snippet(
    id: '3',
    title: 'Fonction factorielle',
    language: 'Python',
    category: 'Algorithmes',
    code: '''
def factorielle(n):
    if n <= 1:
        return 1

    return n * factorielle(n - 1)

print(factorielle(5))
''',
    description: 'Calcule la factorielle d un nombre.',
    tags: ['python', 'fonction', 'recursivite'],
  ),

  Snippet(
    id: '4',
    title: 'Requête SQL SELECT',
    language: 'SQL',
    category: 'Base de données',
    code: '''
SELECT *
FROM utilisateurs
WHERE age >= 18;
''',
    description: 'Récupère les utilisateurs majeurs.',
    tags: ['sql', 'select', 'database'],
  ),

  Snippet(
    id: '5',
    title: 'Fonction JavaScript',
    language: 'JavaScript',
    category: 'Utilitaires',
    code: '''
function addition(a, b) {
  return a + b;
}

console.log(addition(5, 3));
''',
    description: 'Une fonction simple pour additionner deux nombres.',
    tags: ['javascript', 'fonction', 'addition'],
  ),
];
