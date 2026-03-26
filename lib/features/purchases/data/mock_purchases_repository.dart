import 'dart:async';

import '../../../models/purchase.dart';
import '../../../models/inventory_item.dart';

class MockPurchasesRepository {
  final List<Purchase> _purchases = [];

  MockPurchasesRepository() {
    _purchases.addAll([
      Purchase(
        id: 'p1',
        item: InventoryItem(
          id: '3',
          name: 'Wooden Desk',
          sku: 'DESK-WOOD-001',
          stock: 3,
          price: 149.99,
          restockThreshold: 2,
          isOnline: false,
        ),
        quantity: 2,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        type: PurchaseType.restock,
      ),
    ]);
  }

  Future<List<Purchase>> fetchAll() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_purchases);
  }

  Future<void> addPurchase(Purchase purchase) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _purchases.add(purchase);
  }

  Future<Purchase?> markDelivered(String purchaseId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _purchases.indexWhere((p) => p.id == purchaseId);
    if (index == -1) return null;

    final purchase = _purchases[index];
    if (purchase.isDelivered) return purchase;

    final updated = purchase.copyWith(isDelivered: true);
    _purchases[index] = updated;
    return updated;
  }
}
