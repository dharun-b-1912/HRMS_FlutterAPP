import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/employee/domain/models/employee_profile_model.dart';
import 'package:hrms_app/features/employee/domain/repositories/profile_repository.dart';
import 'package:hrms_app/features/employee/data/repositories/mock_profile_repository.dart';
import 'package:hrms_app/features/employee/data/repositories/supabase_profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockProfileRepository();
  }
  return SupabaseProfileRepository();
});

final profileProvider = FutureProvider<EmployeeProfileModel>((ref) async {
  // Invalidate when switching active test account
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(profileRepositoryProvider);
  return await repo.getProfile();
});
