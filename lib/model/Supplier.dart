class Supplier {
  final String id;
  final String name;
  final String phone;
  final String address;

  const Supplier({
    required this.id,
    required this.name,
    this.phone = '',
    this.address = '',
  });

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'address': address,
  };

  factory Supplier.fromJson(Map<String, Object?> json) => Supplier(
    id: (json['id'] as String?) ?? '',
    name: (json['name'] as String?) ?? '',
    phone: (json['phone'] as String?) ?? '',
    address: (json['address'] as String?) ?? '',
  );

  Supplier copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
  }) => Supplier(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    address: address ?? this.address,
  );
}
