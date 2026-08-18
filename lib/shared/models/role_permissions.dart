import 'user_role.dart';

abstract class RolePermissions {
  static bool showsTeamStatus(UserRole role) {
    return role == UserRole.teamLead || role == UserRole.manager;
  }

  static bool showsTeamTrends(UserRole role) {
    return role == UserRole.manager;
  }

  static List<String> approvableTypes(UserRole role) {
    if (role == UserRole.teamLead) return ['Leave', 'WFH'];
    if (role == UserRole.manager) return ['Leave', 'WFH', 'Expense'];
    if (role == UserRole.hr) {
      return ['Leave', 'WFH', 'Expense', 'Payroll Audit'];
    }
    return [];
  }

  static bool showsHrTools(UserRole role) => role == UserRole.hr;

  static bool showsTeamManagementSection(UserRole role) {
    return role == UserRole.teamLead || role == UserRole.manager;
  }
}
