import 'package:hrms_app/features/auth/domain/models/company_model.dart';
import 'package:hrms_app/features/auth/domain/models/user_model.dart';
import 'package:hrms_app/features/auth/domain/models/test_account.dart';
import 'package:hrms_app/shared/models/user_role.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';

class TestAccountRepository {
  final LocalStorageService _localStorage;

  static const String _activeTestRoleKey = 'hrms_active_test_role';

  TestAccountRepository(this._localStorage);

  static const Company testCompany = Company(
    id: 'TEST-COMPANY-001',
    name: 'Spear Technologies Pvt Ltd',
    code: 'SPEAR-TECH',
    logoUrl: null,
    domain: 'speartech.com',
  );

  static final List<TestAccount> allTestAccounts = [
    const TestAccount(
      isDefault: true,
      department: 'Engineering',
      designation: 'Software Developer',
      roleLabel: 'Employee',
      contextLabel: 'Self',
      user: UserModel(
        id: 'usr_arun_001',
        email: 'arun.employee@test.com',
        firstName: 'Arun',
        lastName: 'Kumar',
        employeeId: 'EMP001',
        role: UserRole.employee,
        companyId: 'TEST-COMPANY-001',
        company: testCompany,
        designation: 'Software Developer',
        department: 'Engineering',
        permissions: ['attendance.check_in', 'leave.apply', 'payroll.view'],
      ),
    ),
    const TestAccount(
      department: 'Engineering',
      designation: 'Team Lead',
      roleLabel: 'Team Lead',
      contextLabel: 'Team',
      user: UserModel(
        id: 'usr_deepa_001',
        email: 'deepa.lead@test.com',
        firstName: 'Deepa',
        lastName: 'S.',
        employeeId: 'TL001',
        role: UserRole.teamLead,
        companyId: 'TEST-COMPANY-001',
        company: testCompany,
        designation: 'Team Lead',
        department: 'Engineering',
        permissions: [
          'attendance.check_in',
          'leave.apply',
          'payroll.view',
          'manager.team.view',
          'manager.leave.approve',
        ],
      ),
    ),
    const TestAccount(
      department: 'Engineering',
      designation: 'Engineering Manager',
      roleLabel: 'Manager',
      contextLabel: 'Department',
      user: UserModel(
        id: 'usr_karthik_001',
        email: 'karthik.manager@test.com',
        firstName: 'Karthik',
        lastName: 'N.',
        employeeId: 'MGR001',
        role: UserRole.manager,
        companyId: 'TEST-COMPANY-001',
        company: testCompany,
        designation: 'Engineering Manager',
        department: 'Engineering',
        permissions: [
          'attendance.check_in',
          'leave.apply',
          'payroll.view',
          'manager.team.view',
          'manager.leave.approve',
          'manager.reports.view',
        ],
      ),
    ),
    const TestAccount(
      department: 'Human Resources',
      designation: 'HR Head',
      roleLabel: 'HR Head',
      contextLabel: 'Company HR',
      user: UserModel(
        id: 'usr_anitha_001',
        email: 'anitha.hr@test.com',
        firstName: 'Anitha',
        lastName: 'Raj',
        employeeId: 'HR001',
        role: UserRole.hr,
        companyId: 'TEST-COMPANY-001',
        company: testCompany,
        designation: 'HR Head',
        department: 'Human Resources',
        permissions: [
          'attendance.manage',
          'leave.manage',
          'payroll.manage',
          'hr.onboarding',
        ],
      ),
    ),
    // NOTE: Company Admin is intentionally OUT OF SCOPE for the mobile application. Mobile scope is strictly 4 roles (Employee, Team Lead, Manager, HR Head).
  ];

  TestAccount get defaultAccount => allTestAccounts.firstWhere((acc) => acc.isDefault);

  Future<TestAccount> getActiveTestAccount() async {
    final roleStr = _localStorage.getString(_activeTestRoleKey);
    if (roleStr != null && roleStr.isNotEmpty) {
      final role = UserRole.fromString(roleStr);
      final found = allTestAccounts.firstWhere(
        (acc) => acc.role == role,
        orElse: () => defaultAccount,
      );
      return found;
    }
    return defaultAccount;
  }

  Future<void> setActiveTestAccount(UserRole role) async {
    await _localStorage.setString(_activeTestRoleKey, role.toFormattedString());
  }

  Future<void> resetToDefault() async {
    await _localStorage.remove(_activeTestRoleKey);
  }
}
