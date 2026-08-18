enum UserRole {
  employee,
  teamLead,
  manager,
  hr;

  static UserRole fromString(String role) {
    switch (role.toUpperCase()) {
      case 'EMPLOYEE':
        return UserRole.employee;
      case 'TEAM_LEAD':
        return UserRole.teamLead;
      case 'MANAGER':
        return UserRole.manager;
      case 'HR':
        return UserRole.hr;
      default:
        return UserRole.employee;
    }
  }

  String toFormattedString() {
    switch (this) {
      case UserRole.employee:
        return 'EMPLOYEE';
      case UserRole.teamLead:
        return 'TEAM_LEAD';
      case UserRole.manager:
        return 'MANAGER';
      case UserRole.hr:
        return 'HR';
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.employee:
        return 'Employee';
      case UserRole.teamLead:
        return 'Team Lead';
      case UserRole.manager:
        return 'Manager';
      case UserRole.hr:
        return 'HR Admin';
    }
  }

  bool get isManagerOrLead => this == UserRole.teamLead || this == UserRole.manager;
  bool get canApproveLeave => this == UserRole.teamLead || this == UserRole.manager || this == UserRole.hr;
}
