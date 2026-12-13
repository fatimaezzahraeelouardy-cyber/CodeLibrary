import 'package:flutter/material.dart';

import '../models/snippet.dart';
import '../data/sample_snippets.dart';

class SnippetProvider extends ChangeNotifier {
  // 1. Liste des fragments
  final List<Snippet> _snippets = [...sampleSnippets];

  // 2. Identifiants des favoris
  final Set<String> _favoriteIds = {};

  // 3. Recherche
  String _searchQuery = '';

  // 4. Filtres
  String? _selectedLanguage;
  String? _selectedCategory;

  // 5. Getter : consulter tous les fragments
  List<Snippet> get snippets {
    return List.unmodifiable(_snippets);
  }

  // 6. Getter : consulter les favoris
  List<Snippet> get favorites {
    return _snippets
        .where((snippet) => _favoriteIds.contains(snippet.id))
        .toList();
  }

  // 7. Getter : consulter les identifiants favoris
  Set<String> get favoriteIds {
    return Set.unmodifiable(_favoriteIds);
  }

  // 8. Vérifier si un fragment est favori
  bool isFavorite(String snippetId) {
    return _favoriteIds.contains(snippetId);
  }

  // 9. Nombre de fragments
  int get totalSnippets => _snippets.length;

  // 10. Nombre de favoris
  int get totalFavorites => _favoriteIds.length;

  // 11. Recherche actuelle
  String get searchQuery => _searchQuery;

  // 12. Langage sélectionné
  String? get selectedLanguage => _selectedLanguage;

  // 13. Catégorie sélectionnée
  String? get selectedCategory => _selectedCategory;

  // 14. Liste filtrée
  List<Snippet> get filteredSnippets {
    return _snippets.where((snippet) {
      final query = _searchQuery.trim().toLowerCase();

      final matchesSearch =
          snippet.title.toLowerCase().contains(query) ||
          snippet.language.toLowerCase().contains(query) ||
          snippet.category.toLowerCase().contains(query) ||
          snippet.tags.any((tag) => tag.toLowerCase().contains(query));

      final matchesLanguage =
          _selectedLanguage == null || snippet.language == _selectedLanguage;

      final matchesCategory =
          _selectedCategory == null || snippet.category == _selectedCategory;

      return matchesSearch && matchesLanguage && matchesCategory;
    }).toList();
  }

  // 15. Ajouter un fragment
  bool addSnippet(Snippet snippet) {
    final title = snippet.title.trim();
    final code = snippet.code.trim();

    if (title.isEmpty || code.isEmpty) {
      return false;
    }

    if (_snippets.any((item) => item.id == snippet.id)) {
      return false;
    }

    _snippets.add(snippet.copyWith(title: title, code: code));

    notifyListeners();

    return true;
  }

  // 16. Modifier un fragment
  bool updateSnippet(Snippet updatedSnippet) {
    final index = _snippets.indexWhere(
      (snippet) => snippet.id == updatedSnippet.id,
    );

    if (index == -1) {
      return false;
    }

    if (updatedSnippet.title.trim().isEmpty ||
        updatedSnippet.code.trim().isEmpty) {
      return false;
    }

    _snippets[index] = updatedSnippet.copyWith(
      title: updatedSnippet.title.trim(),
      code: updatedSnippet.code.trim(),
    );

    notifyListeners();

    return true;
  }

  // 17. Supprimer un fragment
  bool deleteSnippet(String snippetId) {
    final index = _snippets.indexWhere((snippet) => snippet.id == snippetId);

    if (index == -1) {
      return false;
    }

    _snippets.removeAt(index);

    // Supprimer également son favori
    _favoriteIds.remove(snippetId);

    notifyListeners();

    return true;
  }

  // 18. Ajouter ou retirer un favori
  void toggleFavorite(String snippetId) {
    final exists = _snippets.any((snippet) => snippet.id == snippetId);

    if (!exists) {
      return;
    }

    if (_favoriteIds.contains(snippetId)) {
      _favoriteIds.remove(snippetId);
    } else {
      _favoriteIds.add(snippetId);
    }

    notifyListeners();
  }

  // 19. Modifier la recherche
  void searchSnippets(String query) {
    _searchQuery = query;

    notifyListeners();
  }

  // 20. Filtrer par langage
  void filterByLanguage(String? language) {
    _selectedLanguage = language;

    notifyListeners();
  }

  // 21. Filtrer par catégorie
  void filterByCategory(String? category) {
    _selectedCategory = category;

    notifyListeners();
  }

  // 22. Réinitialiser les filtres
  void clearFilters() {
    _searchQuery = '';
    _selectedLanguage = null;
    _selectedCategory = null;

    notifyListeners();
  }

  // 23. Trouver un fragment par son identifiant
  Snippet? getSnippetById(String id) {
    for (final snippet in _snippets) {
      if (snippet.id == id) {
        return snippet;
      }
    }

    return null;
  }

  // 24. Langages disponibles
  List<String> get availableLanguages {
    return _snippets.map((snippet) => snippet.language).toSet().toList()
      ..sort();
  }

  // 25. Catégories disponibles
  List<String> get availableCategories {
    return _snippets.map((snippet) => snippet.category).toSet().toList()
      ..sort();
  }
}
