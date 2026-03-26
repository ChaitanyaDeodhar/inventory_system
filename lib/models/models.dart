// lib/models/models.dart

class User {
  final String id;
  final String name;
  final String role; // 'boss' or 'employee'
  
  User({required this.id, required this.name, required this.role});
}

class Product {
  final String id;
  final String name;
  final String sku;
  final int quantity;
  final double price;
  final int restockThreshold;
  final String channel; // 'physical' or 'online'
  
  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.quantity,
    required this.price,
    required this.restockThreshold,
    required this.channel,
  });
  
  bool get isLowStock => quantity <= restockThreshold;
}

class Customer {
  final String id;
  final String name;
  final String phone;
  final String district;
  final String address;
  final DateTime birthday;
  
  Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.district,
    required this.address,
    required this.birthday,
  });
}

class Sale {
  final String id;
  final String customerId;
  final String customerName;
  final List<SaleItem> items;
  final double totalAmount;
  final String employeeId;
  final String employeeName;
  final DateTime date;
  final String status; // 'pending' or 'confirmed'
  
  Sale({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.items,
    required this.totalAmount,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    required this.status,
  });
}

class SaleItem {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  
  SaleItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });
}

class Purchase {
  final String id;
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final DateTime date;
  final String type; // 'restock' or 'new_product'
  
  Purchase({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.date,
    required this.type,
  });
}