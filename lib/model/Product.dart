class Product {
  final String id;
  final String name;
  final String categoryId;
  final int stock;

  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.stock,
  });

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'categoryId': categoryId,
    'stock': stock,
  };

  factory Product.fromJson(Map<String, Object?> json) => Product(
    id: (json['id'] as String?) ?? '',
    name: (json['name'] as String?) ?? '',
    categoryId: (json['categoryId'] as String?) ?? '',
    stock: (json['stock'] as num?)?.toInt() ?? 0,
  );

  Product copyWith({
    String? id,
    String? name,
    String? categoryId,
    int? stock,
  }) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    stock: stock ?? this.stock,
  );
}
