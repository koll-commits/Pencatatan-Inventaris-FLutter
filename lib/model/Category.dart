class Category {
  final String id;
  final String name;
  final String description;

  const Category({required this.id, required this.name, this.description = ''});

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'description': description,
  };

  factory Category.fromJson(Map<String, Object?> json) => Category(
    id: (json['id'] as String?) ?? '',
    name: (json['name'] as String?) ?? '',
    description: (json['description'] as String?) ?? '',
  );

  Category copyWith({String? id, String? name, String? description}) =>
      Category(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
      );
}
