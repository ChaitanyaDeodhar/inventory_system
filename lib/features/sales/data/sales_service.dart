// lib/features/sales/data/sales_service.dart

import '../../../models/models.dart';

class SalesService {
  static List<Sale> getMockSales() {
    return [
      Sale(
        id: '1',
        customerId: '1',
        customerName: 'John Doe',
        items: [
          SaleItem(productId: '1', productName: 'Laptop Pro 15', quantity: 1, price: 1200.0),
        ],
        totalAmount: 1200.0,
        employeeId: '2',
        employeeName: 'Employee User',
        date: DateTime.now().subtract(const Duration(days: 1)),
        status: 'pending',
      ),
      Sale(
        id: '2',
        customerId: '2',
        customerName: 'Jane Smith',
        items: [
          SaleItem(productId: '2', productName: 'Wireless Mouse', quantity: 2, price: 25.0),
          SaleItem(productId: '3', productName: 'USB-C Cable', quantity: 3, price: 15.0),
        ],
        totalAmount: 95.0,
        employeeId: '2',
        employeeName: 'Employee User',
        date: DateTime.now().subtract(const Duration(days: 2)),
        status: 'confirmed',
      ),
    ];
  }
  
  static List<Sale> getPendingSales() {
    return getMockSales().where((s) => s.status == 'pending').toList();
  }
  
  static void confirmSale(String saleId) {
    print('Confirmed sale: $saleId');
  }
  
  static void createSale(Sale sale) {
    print('Created sale: ${sale.id}');
  }
}