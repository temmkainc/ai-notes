class Note {
  final String id;
  final String title;
  final String original;
  String? summary;
  List<String> tags;
  DateTime createdAt;

  Note({
    required this.id,
    required this.title,
    required this.original,
    this.summary,
    this.tags = const [],
    required this.createdAt,
  });

  Note copyWith({
    String? id,
    String? title,
    String? original,
    DateTime? createdAt,
    String? summary,
    List<String>? tags,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      original: original ?? this.original,
      createdAt: createdAt ?? this.createdAt,
      summary: summary ?? this.summary,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'original': original,
    'summary': summary,
    'tags': tags,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Note.fromMap(Map m) => Note(
    id: m['id'],
    title: m['title'],
    original: m['original'],
    summary: m['summary'],
    tags: List<String>.from(m['tags'] ?? []),
    createdAt: DateTime.parse(m['createdAt']),
  );
}
