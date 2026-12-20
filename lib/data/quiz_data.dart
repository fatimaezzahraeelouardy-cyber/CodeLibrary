import '../models/quiz_question.dart';

final List<QuizQuestion> demoQuiz = [
  QuizQuestion(
    question: 'Quel mot-clé Dart permet une seule affectation avec une valeur connue à l’exécution ?',
    options: ['var', 'final', 'let', 'const'],
    correctIndex: 1,
    explanation: 'En Dart, "final" définit une variable assignable une seule fois à l\'exécution.',
  ),
  QuizQuestion(
    question: 'Quelle propriété donne la longueur d’une liste en Dart ?',
    options: ['size()', 'count', 'length', 'len'],
    correctIndex: 2,
    explanation: 'En Dart, List possède la propriété "length".',
  ),
  QuizQuestion(
    question: 'Quelle balise HTML définit un paragraphe ?',
    options: ['<p>', '<para>', '<text>', '<div>'],
    correctIndex: 0,
    explanation: '<p> définit un paragraphe en HTML.',
  ),
  QuizQuestion(
    question: 'En Python, quel type de données est immuable ?',
    options: ['list', 'dict', 'set', 'tuple'],
    correctIndex: 3,
    explanation: 'Les tuples sont immuables en Python.',
  ),
  QuizQuestion(
    question: 'Quel opérateur JS compare valeur ET type ?',
    options: ['==', '===', '=', '!='],
    correctIndex: 1,
    explanation: '=== compare valeur et type (égalité stricte).',
  ),
  QuizQuestion(
    question:
        'Quelle classe étendre pour créer un widget sans état en Flutter ?',
    options: ['StatelessWidget', 'StatefulWidget', 'Widget', 'Component'],
    correctIndex: 0,
    explanation:
        'Un StatelessWidget décrit son interface sans objet State associé.',
  ),
  QuizQuestion(
    question: 'En SQL, quelle clause filtre les résultats groupés ?',
    options: ['WHERE', 'FILTER', 'HAVING', 'GROUP'],
    correctIndex: 2,
    explanation: 'HAVING filtre après GROUP BY.',
  ),
];
