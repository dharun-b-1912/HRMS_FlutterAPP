import 'package:hrms_app/shared/models/user_role.dart';
import 'user_model.dart';
import 'company_model.dart';

class TestAccount {
  final UserModel user;
  final String designation;
  final String department;
  final String roleLabel;
  final String contextLabel;
  final bool isDefault;

  const TestAccount({
    required this.user,
    required this.designation,
    required this.department,
    required this.roleLabel,
    required this.contextLabel,
    this.isDefault = false,
  });

  UserRole get role => user.role;
  String get name => user.fullName;
  String get email => user.email;
  String get employeeId => user.employeeId;
  Company? get company => user.company;
}
