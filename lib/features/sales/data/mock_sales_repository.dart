import 'dart:async';

import '../../../models/sale.dart';
import '../../../models/customer.dart';
import '../../../models/inventory_item.dart';

class MockSalesRepository {
  final List<Sale> _sales = [];

  MockSalesRepository() {
    // Seed with a couple of sample sales
    _sales.addAll([
      Sale(
        id: 's1',
        customer: Customer(
          id: 'c1',
          name: 'Alice Gomez',
          phone: '+1 555 123 4567',
          district: 'Downtown',
          address: '123 Main Street',
          totalExpenditure: 1250.50,
          isFirstTimeCustomer: false,
          createdAt: DateTime.now().subtract(const Duration(days: 45)),
        ),
        items: [
          SaleLineItem(
            item: InventoryItem(
              id: '1',
              name: 'Blue T-Shirt',
              sku: 'TSHIRT-BLU-001',
              stock: 34,
              price: 19.99,
              restockThreshold: 10,
              isOnline: true,
            ),
            quantity: 1,
          ),
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        status: SaleStatus.confirmed,
        createdBy: 'Boss',
        channel: 'online',
      ),
    ]);
  }

  Future<List<Sale>> fetchAll() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_sales);
  }

  Future<void> addSale(Sale sale) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _sales.add(sale);
  }

  Future<void> confirmSale(String saleId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _sales.indexWhere((s) => s.id == saleId);
    if (index == -1) return;
    _sales[index] = _sales[index].copyWith(status: SaleStatus.confirmed);
  }
}
