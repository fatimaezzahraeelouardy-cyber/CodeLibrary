import 'dart:convert';

import 'package:codelibrary/models/snippet.dart';
import 'package:codelibrary/models/library_data.dart';
import 'package:codelibrary/providers/quiz_provider.dart';
import 'package:codelibrary/providers/snippet_provider.dart';
import 'package:codelibrary/utils/syntax_highlighter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Snippet sample({String id = 'example'}) => Snippet(
  id: id,
  title: '  Exemple ',
  language: 'Dart',
  category: 'Autres',
  code: '  print(42);\n',
  tags: [' Go ', 'Go', ''],
);

void main() {
  late SnippetProvider library;
  setUp(() => library = SnippetProvider());

  test('Coloration du code sans altérer les chaînes ni les espaces', () {
    for (final (language, marker) in [
      ('Python', '#'),
      ('SQL', '--'),
      ('Dart', '//'),
    ]) {
      final code = "  '$marker texte' $marker note\n";
      final span = SyntaxHighlighter.build(code, language: language);
      expect(span.toPlainText(), code);
      final comments = span.children!.whereType<TextSpan>().where(
        (s) => s.style?.fontStyle == FontStyle.italic,
      );
      expect(comments.single.text, '$marker note');
    }
  });

  test('Ajout et modification valident les champs sans altérer le code', () {
    final s = sample();
    for (final invalid in [
      s.copyWith(title: '  '),
      s.copyWith(code: '\n\t'),
      s.copyWith(language: ''),
      s.copyWith(category: ' '),
      sample(id: ' '),
    ]) {
      expect(library.addSnippet(invalid), isFalse);
    }
    expect(library.addSnippet(s), isTrue);
    expect(library.addSnippet(s), isFalse);
    expect(library.updateSnippet(s.copyWith(code: '  ')), isFalse);
    expect(library.updateSnippet(sample(id: 'absent')), isFalse);
    expect(library.snippets.first.title, 'Exemple');
    expect(library.snippets.first.tags, ['Go']);
    expect(library.snippets.first.code, '  print(42);\n');
    expect(() => library.snippets.first.tags.add('x'), throwsUnsupportedError);
  });

  test('Recherche textuelle et filtres exacts se combinent', () {
    library.addSnippet(sample());
    expect(library.search(query: '  ALGORITHMES  ').map((s) => s.id), [
      '1',
      '5',
    ]);
    expect(library.search(query: 'EXEMPLE').single.id, 'example');
    expect(library.search(query: 'python').single.id, '3');
    expect(library.search(query: 'performance').single.id, '2');
    expect(library.search(language: 'Go'), isEmpty);
    expect(
      library
          .search(category: 'Algorithmes', language: 'Dart', query: 'boucle')
          .single
          .id,
      '5',
    );
    expect(
      library.search(category: 'Algorithmes', language: 'Python'),
      isEmpty,
    );
    expect(library.search().length, 6);
  });

  test('Favoris cohérents, y compris après édition et suppression', () {
    library.toggleFavorite('absent');
    expect(library.favoriteIds, isEmpty);
    final s = sample();
    library.addSnippet(s);
    library.toggleFavorite(s.id);
    library.toggleFavorite(s.id);
    expect(library.favorites, isEmpty);
    library.toggleFavorite(s.id);
    library.updateSnippet(s.copyWith(title: 'Modifié'));
    expect(library.favorites.single.title, 'Modifié');
    library.recordView(s.id);
    expect(library.deleteSnippet(s.id), isTrue);
    expect(library.deleteSnippet(s.id), isFalse);
    expect(library.favoriteIds, isEmpty);
    expect(library.recentlyViewed, isEmpty);
  });

  test('Historique unique, limité et trié par dernière consultation', () {
    for (var i = 10; i < 22; i++) {
      library.addSnippet(sample(id: '$i'));
      library.recordView('$i');
    }
    library.recordView('13');
    library.recordView('absent');
    expect(library.recentlyViewed, [
      '13',
      '21',
      '20',
      '19',
      '18',
      '17',
      '16',
      '15',
      '14',
      '12',
    ]);
  });

  test(
    'Export et restauration préservent les données sans les consultations',
    () {
      library.addSnippet(sample());
      library.toggleFavorite('example');
      library.recordView('1');
      final backup = library.exportLibrary();
      expect(jsonDecode(backup), isNot(contains('recent')));
      library.deleteSnippet('example');
      library.restore(LibraryData.decode(backup));
      expect(library.favorites.single.code, sample().code);
      expect(library.recentlyViewed, isEmpty);
      expect(library.exportLibrary(), backup);
    },
  );

  test('Une sauvegarde invalide ne remplace rien', () {
    final original = library.exportLibrary();
    for (final invalid in [
      '[]',
      'not json',
      '{}',
      jsonEncode({
        ...jsonDecode(original) as Map,
        'favorites': ['unknown'],
      }),
      jsonEncode({
        ...jsonDecode(original) as Map,
        'snippets': [sample(), sample()],
      }),
      jsonEncode({
        ...jsonDecode(original) as Map,
        'snippets': [sample().copyWith(code: ' ')],
      }),
      jsonEncode({...jsonDecode(original) as Map, 'version': 99}),
    ]) {
      expect(
        () => library.restore(LibraryData.decode(invalid)),
        throwsFormatException,
      );
      expect(library.exportLibrary(), original);
    }
  });

  test('Un échec de sauvegarde est visible et peut être réessayé', () async {
    var fail = true;
    final p = SnippetProvider(
      onSave: (text) async {
        if (fail) throw Exception();
      },
    );
    await p.save();
    expect(p.saveFailed, isTrue);
    fail = false;
    await p.save();
    expect(p.saveFailed, isFalse);
  });

  test('Quiz, un point maximum par question et redémarrage complet', () {
    final quiz = QuizProvider();
    quiz.next();
    expect(quiz.current, 0);
    for (final question in quiz.questions) {
      quiz.answer(question.correctIndex);
      quiz.answer(question.correctIndex);
      quiz.next();
    }
    expect(quiz.score, 7);
    expect(quiz.finished, isTrue);
    quiz.restart();
    expect(quiz.current, 0);
    expect(quiz.selectedIndex, isNull);
    expect(quiz.finished, isFalse);
    expect(quiz.score, 0);
  });
}
