import 'customer.dart';
import 'inventory_item.dart';

enum SaleStatus { pending, confirmed }

class SaleLineItem {
  final InventoryItem item;
  final int quantity;

  SaleLineItem({
    required this.item,
    required this.quantity,
  });

  SaleLineItem copyWith({
    InventoryItem? item,
    int? quantity,
  }) {
    return SaleLineItem(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
    );
  }
}

class Sale {
  final String id;
  final Customer customer;
  final List<SaleLineItem> items;
  final DateTime createdAt;
  final SaleStatus status;
  final String createdBy;
  final String channel; // 'physical' or 'online'

  Sale({
    required this.id,
    required this.customer,
    required this.items,
    required this.createdAt,
    required this.status,
    required this.createdBy,
    required this.channel,
  });

  Sale copyWith({
    String? id,
    Customer? customer,
    List<SaleLineItem>? items,
    DateTime? createdAt,
    SaleStatus? status,
    String? createdBy,
    String? channel,
  }) {
    return Sale(
      id: id ?? this.id,
      customer: customer ?? this.customer,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      channel: channel ?? this.channel,
    );
  }
}
