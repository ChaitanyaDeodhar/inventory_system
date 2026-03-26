import 'dart:async';

import '../../../models/inventory_item.dart';

class MockInventoryRepository {
  final List<InventoryItem> _items = [
    InventoryItem(
      id: '1',
      name: 'Blue T-Shirt',
      sku: 'TSHIRT-BLU-001',
      stock: 34,
      price: 19.99,
      restockThreshold: 10,
      isOnline: true,
    ),
    InventoryItem(
      id: '2',
      name: 'Red Mug',
      sku: 'MUG-RED-002',
      stock: 8,
      price: 12.50,
      restockThreshold: 15,
      isOnline: true,
    ),
    InventoryItem(
      id: '3',
      name: 'Wooden Desk',
      sku: 'DESK-WOOD-001',
      stock: 3,
      price: 149.99,
      restockThreshold: 2,
      isOnline: false,
    ),
    InventoryItem(
      id: '4',
      name: 'Bluetooth Keyboard',
      sku: 'KB-BT-001',
      stock: 12,
      price: 59.99,
      restockThreshold: 5,
      isOnline: true,
    ),
  ];

  Future<List<InventoryItem>> fetchAll() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_items);
  }

  Future<List<InventoryItem>> fetchByOnline(bool isOnline) async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_items);
  }

  Future<void> updateRestockThreshold(String id, int threshold) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _items[index] = _items[index].copyWith(restockThreshold: threshold);
  }

  Future<void> decrementStock(String id, int quantity) async {
    await Future.delayed(const Duration(milliseconds: 120));
    if (quantity <= 0) return;
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final current = _items[index];
    final nextStock = (current.stock - quantity).clamp(0, 1 << 30);
    _items[index] = current.copyWith(stock: nextStock);
  }

  Future<void> incrementStock(String id, int quantity) async {
    await Future.delayed(const Duration(milliseconds: 120));
    if (quantity <= 0) return;
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final current = _items[index];
    _items[index] = current.copyWith(stock: current.stock + quantity);
  }

  Future<void> addOrIncrementItem(InventoryItem item, int quantity) async {
    await Future.delayed(const Duration(milliseconds: 120));
    if (quantity <= 0) return;
    final index = _items.indexWhere((existing) => existing.id == item.id);
    if (index == -1) {
      _items.add(item.copyWith(stock: quantity));
      return;
    }
    final current = _items[index];
    _items[index] = current.copyWith(stock: current.stock + quantity);
  }

  Future<List<InventoryItem>> fetchLowStock() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _items.where((item) => item.stock <= item.restockThreshold).toList(growable: false);
  }
}
