enum UserRole {
  boss,
  employee,
}

extension UserRoleExt on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.boss:
        return 'Boss';
      case UserRole.employee:
        return 'Employee';
    }
  }
}
