import 'dart:async';

import '../../../models/customer.dart';

class MockCustomerRepository {
  final List<Customer> _customers = [
    Customer(
      id: 'c1',
      name: 'Alice Gomez',
      phone: '+1 555 123 4567',
      district: 'Downtown',
      address: '123 Main Street',
      totalExpenditure: 1250.50,
      isFirstTimeCustomer: false,
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
    ),
    Customer(
      id: 'c2',
      name: 'Bob Chen',
      phone: '+1 555 987 6543',
      district: 'Uptown',
      address: '456 Oak Avenue',
      totalExpenditure: 0,
      isFirstTimeCustomer: true,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
  ];

  Future<List<Customer>> fetchAll() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_customers);
  }

  Future<List<Customer>> search(String query) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) {
      return List.unmodifiable(_customers);
    }
    return _customers
        .where((customer) =>
            customer.name.toLowerCase().contains(lower) ||
            customer.phone.toLowerCase().contains(lower) ||
            customer.district.toLowerCase().contains(lower) ||
            customer.address.toLowerCase().contains(lower))
        .toList(growable: false);
  }

  Future<void> addCustomer(Customer customer) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _customers.add(customer);
  }

  Future<void> incrementTotalExpenditure({
    required String customerId,
    required double amount,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));
    if (amount <= 0) return;

    final index = _customers.indexWhere((c) => c.id == customerId);
    if (index == -1) return;

    final existing = _customers[index];
    _customers[index] = existing.copyWith(
      totalExpenditure: existing.totalExpenditure + amount,
      isFirstTimeCustomer: false,
    );
  }
}
