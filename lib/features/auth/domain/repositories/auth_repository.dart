import '../models/user_model.dart';
import '../../../../shared/models/user_role.dart';

abstract class AuthRepository {
  Future<UserModel> login({
    required String email,
    required String password,
    UserRole? requestedRole,
  });

  Future<void> logout();

  Future<UserModel?> getCurrentUser();

  Future<bool> isAuthenticated();

  Future<void> requestPasswordReset(String email);
}
