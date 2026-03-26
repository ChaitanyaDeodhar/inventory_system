import '../../../models/user_role.dart';

class AuthState {
  final UserRole? role;

  const AuthState({this.role});

  bool get isLoggedIn => role != null;

  AuthState copyWith({UserRole? role}) {
    return AuthState(role: role ?? this.role);
  }
}
