import 'package:flutter/foundation.dart';

import '../models/library_data.dart';
import '../models/snippet.dart';

class SnippetProvider extends ChangeNotifier {
  SnippetProvider({LibraryData? initial, this.onSave})
    : _data = initial ?? LibraryData.demo();

  final Future<void> Function(String)? onSave;
  LibraryData _data;
  bool _disposed = false;
  bool _saveFailed = false;
  int _revision = 0;

  List<Snippet> get snippets => List.unmodifiable(_data.snippets);
  Set<String> get favoriteIds => Set.unmodifiable(_data.favorites);
  List<String> get recentlyViewed => List.unmodifiable(_data.recent);
  List<Snippet> get favorites =>
      _data.snippets.where((s) => isFavorite(s.id)).toList();
  bool get saveFailed => _saveFailed;

  List<String> get languages =>
      _data.snippets.map((s) => s.language).toSet().toList()..sort();
  List<String> get categories =>
      _data.snippets.map((s) => s.category).toSet().toList()..sort();

  // Le texte et les filtres appartiennent à la route de liste.
  List<Snippet> search({
    String query = '',
    String? language,
    String? category,
  }) {
    final q = query.trim().toLowerCase();
    return _data.snippets.where((s) {
      if (language != null && s.language != language) return false;
      if (category != null && s.category != category) return false;
      return q.isEmpty ||
          [
            s.title,
            s.language,
            s.category,
            ...s.tags,
          ].any((value) => value.toLowerCase().contains(q));
    }).toList();
  }

  Snippet? findById(String id) {
    for (final s in _data.snippets) {
      if (s.id == id) return s;
    }
    return null;
  }

  bool addSnippet(Snippet snippet) {
    if (!snippet.isValid || findById(snippet.id) != null) return false;
    _data.snippets.insert(0, snippet);
    _changed();
    return true;
  }

  bool updateSnippet(Snippet updated) {
    final i = _data.snippets.indexWhere((s) => s.id == updated.id);
    if (i == -1 || !updated.isValid) return false;
    _data.snippets[i] = updated;
    _changed();
    return true;
  }

  bool deleteSnippet(String id) {
    if (findById(id) == null) return false;
    _data.snippets.removeWhere((s) => s.id == id);
    _data.favorites.remove(id);
    _data.recent.remove(id);
    _changed();
    return true;
  }

  bool isFavorite(String id) => _data.favorites.contains(id);

  void toggleFavorite(String id) {
    if (findById(id) == null) return;
    if (!_data.favorites.remove(id)) _data.favorites.add(id);
    _changed();
  }

  void recordView(String id) {
    if (findById(id) == null || _data.recent.firstOrNull == id) return;
    _data.recent.remove(id);
    _data.recent.insert(0, id);
    if (_data.recent.length > LibraryData.historyLimit) {
      _data.recent.removeLast();
    }
    _changed();
  }

  String exportLibrary() => _data.encode();

  void restore(LibraryData data) {
    _data = data;
    _changed();
  }

  void _changed() {
    notifyListeners();
    save();
  }

  Future<void> save() async {
    final write = onSave;
    if (write == null) return;
    final revision = ++_revision;
    var failed = false;
    try {
      await write(_data.encode(includeHistory: true));
    } catch (_) {
      failed = true;
    }
    if (!_disposed && revision == _revision && failed != _saveFailed) {
      _saveFailed = failed;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
