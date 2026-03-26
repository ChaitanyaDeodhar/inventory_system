// lib/features/customers/data/customer_service.dart

import '../../../models/models.dart';

class CustomerService {
  static List<Customer> getMockCustomers() {
    return [
      Customer(id: '1', name: 'John Doe', phone: '555-0101', district: 'Downtown', address: '123 Main St', birthday: DateTime(1990, 5, 15)),
      Customer(id: '2', name: 'Jane Smith', phone: '555-0102', district: 'Uptown', address: '456 Oak Ave', birthday: DateTime(1985, 8, 22)),
      Customer(id: '3', name: 'Bob Johnson', phone: '555-0103', district: 'Midtown', address: '789 Pine Rd', birthday: DateTime(1995, 3, 10)),
      Customer(id: '4', name: 'Alice Brown', phone: '555-0104', district: 'Downtown', address: '321 Elm St', birthday: DateTime(1988, 11, 30)),
      Customer(id: '5', name: 'Charlie Wilson', phone: '555-0105', district: 'Uptown', address: '654 Maple Dr', birthday: DateTime(1992, 7, 18)),
    ];
  }
  
  static List<Customer> searchCustomers(String query) {
    if (query.isEmpty) return getMockCustomers();
    
    return getMockCustomers().where((c) {
      return c.name.toLowerCase().contains(query.toLowerCase()) ||
             c.phone.contains(query);
    }).toList();
  }
  
  static void addCustomer(Customer customer) {
    print('Added customer: ${customer.name}');
  }
}