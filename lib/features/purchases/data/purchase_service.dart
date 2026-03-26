// lib/features/purchases/data/purchase_service.dart

import '../../../models/models.dart';

class PurchaseService {
  static List<Purchase> getMockPurchases() {
    return [
      Purchase(id: '1', productId: '1', productName: 'Laptop Pro 15', quantity: 5, price: 1000.0, date: DateTime.now().subtract(const Duration(days: 5)), type: 'restock'),
      Purchase(id: '2', productId: '2', productName: 'Wireless Mouse', quantity: 20, price: 20.0, date: DateTime.now().subtract(const Duration(days: 10)), type: 'restock'),
      Purchase(id: '3', productId: '7', productName: 'New Product', quantity: 10, price: 50.0, date: DateTime.now().subtract(const Duration(days: 15)), type: 'new_product'),
    ];
  }
  
  static void createPurchase(Purchase purchase) {
    print('Created purchase: ${purchase.productName}');
  }
}