class Note {
  const Note({
    this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    required this.categoryName,
    required this.createdAt,
    this.isPinned = false,
  });

  final int? id;
  final String title;
  final String content;
  final int categoryId;
  final String categoryName;
  final DateTime createdAt;
  final bool isPinned;

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'content': content,
    'category_id': categoryId,
    'created_at': createdAt.toIso8601String(),
    'is_pinned': isPinned ? 1 : 0,
  };

  factory Note.fromMap(Map<String, Object?> map) => Note(
    id: map['id'] as int?,
    title: map['title'] as String,
    content: map['content'] as String,
    categoryId: map['category_id'] as int,
    categoryName: map['category_name'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
    isPinned: (map['is_pinned'] as int) == 1,
  );
}
