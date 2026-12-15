class Snippet {
  final String id;
  String title;
  String language;
  String category;
  String code;
  String description;
  List<String> tags;

  Snippet({
    required this.id,
    required this.title,
    required this.language,
    required this.category,
    required this.code,
    this.description = '',
    List<String>? tags,
  }) : tags = tags ?? [];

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
      tags: tags ?? List<String>.from(this.tags),
    );
  }
}