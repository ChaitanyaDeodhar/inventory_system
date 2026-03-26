class InventoryItem {
  final String id;
  final String name;
  final String sku;
  final int stock;
  final double price;
  final int restockThreshold;
  final bool isOnline;

  InventoryItem({
    required this.id,
    required this.name,
    required this.sku,
    required this.stock,
    required this.price,
    required this.restockThreshold,
    required this.isOnline,
  });

  InventoryItem copyWith({
    String? id,
    String? name,
    String? sku,
    int? stock,
    double? price,
    int? restockThreshold,
    bool? isOnline,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      stock: stock ?? this.stock,
      price: price ?? this.price,
      restockThreshold: restockThreshold ?? this.restockThreshold,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}
