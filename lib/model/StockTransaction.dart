class StockTransaction {
  final String id;
  final String productId;
  final String type; // 'in' atau 'out'
  final int quantity;
  final DateTime createdAt;

  const StockTransaction({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.createdAt,
  });

  Map<String, Object?> toJson() => {
    'id': id,
    'productId': productId,
    'type': type,
    'quantity': quantity,
    'createdAt': createdAt.toIso8601String(),
  };

  factory StockTransaction.fromJson(Map<String, Object?> json) =>
      StockTransaction(
        id: (json['id'] as String?) ?? '',
        productId: (json['productId'] as String?) ?? '',
        type: (json['type'] as String?) ?? 'in',
        quantity: (json['quantity'] as num?)?.toInt() ?? 0,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );
}
