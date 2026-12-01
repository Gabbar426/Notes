class NoteCategory {
  const NoteCategory({this.id, required this.name});

  final int? id;
  final String name;

  Map<String, Object?> toMap() => {'id': id, 'name': name};

  factory NoteCategory.fromMap(Map<String, Object?> map) =>
      NoteCategory(id: map['id'] as int?, name: map['name'] as String);
}
