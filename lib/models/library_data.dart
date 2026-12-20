import 'dart:convert';

import '../data/demo_data.dart';
import 'snippet.dart';

/// Un instantané de la bibliothèque, sans les données de connexion.
class LibraryData {
  final List<Snippet> snippets;
  final Set<String> favorites;
  final List<String> recent;

  LibraryData._(this.snippets, this.favorites, this.recent);
  factory LibraryData.demo() => LibraryData._(List.of(demoSnippets), {}, []);

  static const historyLimit = 10;

  String encode({bool includeHistory = false}) => jsonEncode({
    'version': 1,
    'snippets': snippets,
    'favorites': favorites.toList(),
    if (includeHistory) 'recent': recent,
  });

  factory LibraryData.decode(String text, {bool includeHistory = false}) {
    try {
      final data = jsonDecode(text) as Map<String, dynamic>;
      if (data['version'] != 1) throw const FormatException();
      final items = (data['snippets'] as List)
          .map((e) => Snippet.fromJson(e as Map<String, dynamic>))
          .toList();
      final ids = <String>{};
      for (final item in items) {
        if (!item.isValid || !ids.add(item.id)) throw const FormatException();
      }
      final favorites = (data['favorites'] as List).cast<String>().toSet();
      final recent = includeHistory
          ? (data['recent'] as List)
                .cast<String>()
                .toSet()
                .take(historyLimit)
                .toList()
          : <String>[];
      if (!ids.containsAll(favorites) || !ids.containsAll(recent)) {
        throw const FormatException();
      }
      return LibraryData._(items, favorites, recent);
    } on TypeError {
      throw const FormatException('Structure de bibliothèque invalide');
    }
  }
}
