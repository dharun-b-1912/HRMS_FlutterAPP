import 'dart:async';
import 'package:hrms_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:hrms_app/features/auth/domain/models/user_model.dart';
import 'package:hrms_app/features/auth/domain/models/company_model.dart';
import 'package:hrms_app/shared/models/user_role.dart';
import 'package:hrms_app/core/storage/secure_storage_service.dart';

class MockAuthRepository implements AuthRepository {
  final SecureStorageService _secureStorage;

  UserModel? _currentUser;

  MockAuthRepository(this._secureStorage);

  static const Company mockCompany = Company(
    id: 'comp_101',
    name: 'Joy Corporate Solutions Pvt Ltd',
    code: 'JCS-IN',
    logoUrl: null,
    domain: 'joycorp.in',
  );

  static const UserModel mockEmployeeUser = UserModel(
    id: 'usr_emp_001',
    email: 'employee@joycorp.in',
    firstName: 'Arjun',
    lastName: 'Sharma',
    employeeId: 'JCS-EMP-204',
    role: UserRole.employee,
    companyId: 'comp_101',
    company: mockCompany,
    designation: 'Senior Software Engineer',
    department: 'Product Engineering',
    avatarUrl: null,
    permissions: ['attendance.check_in', 'leave.apply', 'payroll.view'],
  );

  static const UserModel mockManagerUser = UserModel(
    id: 'usr_mgr_001',
    email: 'manager@joycorp.in',
    firstName: 'Priya',
    lastName: 'Sundaram',
    employeeId: 'JCS-MGR-012',
    role: UserRole.manager,
    companyId: 'comp_101',
    company: mockCompany,
    designation: 'Engineering Manager',
    department: 'Product Engineering',
    avatarUrl: null,
    permissions: [
      'attendance.check_in',
      'leave.apply',
      'payroll.view',
      'manager.team.view',
      'manager.leave.approve',
    ],
  );

  @override
  Future<UserModel> login({
    required String email,
    required String password,
    UserRole? requestedRole,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000));

    if (password.length < 4) {
      throw Exception('Invalid password provided. Minimum 4 characters required.');
    }

    final user = requestedRole == UserRole.manager || email.contains('manager')
        ? mockManagerUser
        : mockEmployeeUser;

    _currentUser = user;
    await _secureStorage.saveAccessToken('mock_access_token_xyz_123');
    await _secureStorage.saveRefreshToken('mock_refresh_token_abc_789');

    return user;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 400));
    _currentUser = null;
    await _secureStorage.clearTokens();
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final token = await _secureStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      _currentUser ??= mockEmployeeUser;
      return _currentUser;
    }
    return null;
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _secureStorage.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    await Future.delayed(const Duration(milliseconds: 800));
  }
}
