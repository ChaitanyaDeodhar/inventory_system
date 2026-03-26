import 'inventory_item.dart';

enum PurchaseType { restock, newProduct }

class Purchase {
  final String id;
  final InventoryItem item;
  final int quantity;
  final DateTime createdAt;
  final PurchaseType type;
  final bool isDelivered;

  Purchase({
    required this.id,
    required this.item,
    required this.quantity,
    required this.createdAt,
    required this.type,
    this.isDelivered = false,
  });

  Purchase copyWith({
    String? id,
    InventoryItem? item,
    int? quantity,
    DateTime? createdAt,
    PurchaseType? type,
    bool? isDelivered,
  }) {
    return Purchase(
      id: id ?? this.id,
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
      type: type ?? this.type,
      isDelivered: isDelivered ?? this.isDelivered,
    );
  }
}
