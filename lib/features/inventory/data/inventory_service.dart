// lib/features/inventory/data/inventory_service.dart

import '../../../models/models.dart';

class InventoryService {
  static List<Product> getMockProducts() {
    return [
      Product(id: '1', name: 'Laptop Pro 15', sku: 'LP-001', quantity: 10, price: 1200.0, restockThreshold: 5, channel: 'physical'),
      Product(id: '2', name: 'Wireless Mouse', sku: 'WM-002', quantity: 3, price: 25.0, restockThreshold: 10, channel: 'physical'),
      Product(id: '3', name: 'USB-C Cable', sku: 'UC-003', quantity: 50, price: 15.0, restockThreshold: 20, channel: 'physical'),
      Product(id: '4', name: 'Monitor 27"', sku: 'MN-004', quantity: 8, price: 350.0, restockThreshold: 5, channel: 'online'),
      Product(id: '5', name: 'Keyboard Mechanical', sku: 'KB-005', quantity: 15, price: 80.0, restockThreshold: 10, channel: 'online'),
      Product(id: '6', name: 'Webcam HD', sku: 'WC-006', quantity: 2, price: 60.0, restockThreshold: 5, channel: 'online'),
    ];
  }
  
  static List<Product> getPhysicalInventory() {
    return getMockProducts().where((p) => p.channel == 'physical').toList();
  }
  
  static List<Product> getOnlineInventory() {
    return getMockProducts().where((p) => p.channel == 'online').toList();
  }
  
  static List<Product> getLowStockProducts() {
    return getMockProducts().where((p) => p.isLowStock).toList();
  }
  
  static void updateProduct(Product product) {
    // In real app, this would update the database
    print('Updated product: ${product.name}');
  }
}