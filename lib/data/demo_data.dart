import '../models/snippet.dart';

final List<Snippet> demoSnippets = [
  Snippet(
    id: '1',
    title: 'Tri de liste',
    language: 'Dart',
    category: 'Algorithmes',
    code: '''void sortList<T extends Comparable>(List<T> list) {
  list.sort();
}

void main() {
  var nums = [3, 1, 4, 1, 5, 9];
  sortList(nums);
  print(nums);
}''',
    description: 'Trie une liste générique en ordre croissant.',
    tags: ['tri', 'liste', 'dart', 'sort'],
  ),
  Snippet(
    id: '2',
    title: 'Debounce function',
    language: 'JavaScript',
    category: 'Utils',
    code: '''function debounce(fn, delay = 300) {
  let timer;
  return (...args) => {
    clearTimeout(timer);
    timer = setTimeout(() => fn(...args), delay);
  };
}''',
    description: "Retarde l'exécution d'une fonction.",
    tags: ['debounce', 'js', 'performance'],
  ),
  Snippet(
    id: '3',
    title: 'Requête HTTP GET',
    language: 'Python',
    category: 'Réseau',
    code: '''import requests

def get_json(url):
    response = requests.get(url, timeout=10)
    response.raise_for_status()
    return response.json()''',
    description: 'Effectue une requête GET et retourne le JSON.',
    tags: ['http', 'api', 'python', 'requests'],
  ),
  Snippet(
    id: '4',
    title: 'Widget bouton stylé',
    language: 'Dart',
    category: 'UI',
    code: '''ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.deepPurple,
    foregroundColor: Colors.white,
  ),
  onPressed: () {},
  child: const Text('Valider'),
)''',
    description: 'Bouton Material arrondi avec couleurs personnalisées.',
    tags: ['flutter', 'widget', 'bouton'],
  ),
  Snippet(
    id: '5',
    title: 'FizzBuzz',
    language: 'Dart',
    category: 'Algorithmes',
    code: '''void fizzBuzz(int n) {
  for (var i = 1; i <= n; i++) {
    if (i % 15 == 0) print("FizzBuzz");
    else if (i % 3 == 0) print("Fizz");
    else if (i % 5 == 0) print("Buzz");
    else print(i);
  }
}''',
    description: 'Implémentation classique de FizzBuzz.',
    tags: ['algo', 'boucle', 'dart'],
  ),
];
