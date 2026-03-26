// lib/features/auth/data/auth_service.dart

import '../../../models/models.dart';

class AuthService {
  static Future<User> login(String role) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (role == 'boss') {
      return User(id: '1', name: 'Boss User', role: 'boss');
    } else {
      return User(id: '2', name: 'Employee User', role: 'employee');
    }
  }
}