class Snippet {
  final String id;
  final String title;
  final String language;
  final String category;
  final String code;
  final String description;
  final List<String> tags;

  Snippet({
    required this.id,
    required this.title,
    required this.language,
    required this.category,
    required this.code,
    required this.description,
    required this.tags,
  });

  // Permet de modifier certaines informations
  // tout en conservant les autres.
  Snippet copyWith({
    String? title,
    String? language,
    String? category,
    String? code,
    String? description,
    List<String>? tags,
  }) {
    return Snippet(
      id: id,
      title: title ?? this.title,
      language: language ?? this.language,
      category: category ?? this.category,
      code: code ?? this.code,
      description: description ?? this.description,
      tags: tags ?? this.tags,
    );
  }
}
