class Customer {
  final String id;
  final String name;
  final String phone;
  final String district;
  final String address;
  final double totalExpenditure;
  final bool isFirstTimeCustomer;
  final DateTime createdAt;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.district,
    required this.address,
    required this.totalExpenditure,
    required this.isFirstTimeCustomer,
    required this.createdAt,
  });

  Customer copyWith({
    String? id,
    String? name,
    String? phone,
    String? district,
    String? address,
    double? totalExpenditure,
    bool? isFirstTimeCustomer,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      district: district ?? this.district,
      address: address ?? this.address,
      totalExpenditure: totalExpenditure ?? this.totalExpenditure,
      isFirstTimeCustomer: isFirstTimeCustomer ?? this.isFirstTimeCustomer,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
