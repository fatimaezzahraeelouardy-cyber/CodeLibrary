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
    required String title,
    required String language,
    required String category,
    required this.code,
    this.description = '',
    Iterable<String> tags = const [],
  }) : title = title.trim(),
       language = language.trim(),
       category = category.trim(),
       tags = List.unmodifiable(
         tags.map((t) => t.trim()).where((t) => t.isNotEmpty).toSet(),
       );

  bool get isValid =>
      id.trim().isNotEmpty &&
      title.isNotEmpty &&
      language.isNotEmpty &&
      category.isNotEmpty &&
      code.trim().isNotEmpty;

  Snippet copyWith({
    String? title,
    String? language,
    String? category,
    String? code,
    String? description,
    List<String>? tags,
  }) => Snippet(
    id: id,
    title: title ?? this.title,
    language: language ?? this.language,
    category: category ?? this.category,
    code: code ?? this.code,
    description: description ?? this.description,
    tags: tags ?? this.tags,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'language': language,
    'category': category,
    'code': code,
    'description': description,
    'tags': tags,
  };

  factory Snippet.fromJson(Map<String, dynamic> json) => Snippet(
    id: json['id'] as String,
    title: json['title'] as String,
    language: json['language'] as String,
    category: json['category'] as String,
    code: json['code'] as String,
    description: json['description'] as String,
    tags: (json['tags'] as List).cast<String>(),
  );
}
