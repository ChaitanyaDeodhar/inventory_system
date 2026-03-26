import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_role.dart';
import 'auth_state.dart';

class AuthNotifier extends ChangeNotifier {
  AuthState _state = const AuthState();

  AuthState get state => _state;

  bool get isLoggedIn => _state.isLoggedIn;
  UserRole? get role => _state.role;

  void loginAs(UserRole role) {
    _state = AuthState(role: role);
    notifyListeners();
  }

  void logout() {
    _state = const AuthState();
    notifyListeners();
  }
}

final authNotifierProvider = ChangeNotifierProvider<AuthNotifier>((ref) {
  return AuthNotifier();
});
