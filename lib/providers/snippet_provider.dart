import 'package:flutter/foundation.dart';
import '../models/snippet.dart';
import '../data/demo_data.dart';
import '../utils/file_service.dart';

class SnippetProvider extends ChangeNotifier {
  final List<Snippet> _snippets = List.from(demoSnippets);
  final Set<String> _favoriteIds = {};
  String _query = '';
  final List<String> _recentlyViewed = [];

  List<Snippet> get snippets => List.unmodifiable(_snippets);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  String get query => _query;
  List<String> get recentlyViewed => List.unmodifiable(_recentlyViewed);

  List<Snippet> get favorites =>
      _snippets.where((s) => _favoriteIds.contains(s.id)).toList();

  List<Snippet> get filteredSnippets {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return snippets;
    return _snippets.where((s) {
      return s.title.toLowerCase().contains(q) ||
          s.language.toLowerCase().contains(q) ||
          s.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  Snippet? findById(String id) {
    for (final s in _snippets) {
      if (s.id == id) return s;
    }
    return null;
  }

  void addSnippet(Snippet snippet) {
    _snippets.add(snippet);
    notifyListeners();
  }

  void updateSnippet(Snippet updated) {
    final i = _snippets.indexWhere((s) => s.id == updated.id);
    if (i != -1) {
      _snippets[i] = updated;
      notifyListeners();
    }
  }

  void deleteSnippet(String id) {
    _snippets.removeWhere((s) => s.id == id);
    _favoriteIds.remove(id);
    notifyListeners();
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void recordView(String id) {
    _recentlyViewed.remove(id);
    _recentlyViewed.insert(0, id);
    if (_recentlyViewed.length > 10) _recentlyViewed.removeLast();
    notifyListeners();
  }

  Future<int> importFromFile() async {
    final imported = await FileService.importFromTxt();
    if (imported == null || imported.isEmpty) return 0;
    int added = 0;
    for (final s in imported) {
      if (!_snippets.any((e) => e.title == s.title && e.code == s.code)) {
        _snippets.add(s);
        added++;
      }
    }
    notifyListeners();
    return added;
  }
}