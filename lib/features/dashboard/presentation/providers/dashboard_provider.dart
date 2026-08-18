import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:hrms_app/features/dashboard/data/repositories/mock_dashboard_repository.dart';
import 'package:hrms_app/features/dashboard/data/repositories/supabase_dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockDashboardRepository();
  }
  return SupabaseDashboardRepository();
});

final employeeDashboardDataProvider = FutureProvider<EmployeeDashboardData>((ref) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(dashboardRepositoryProvider);
  return await repo.getEmployeeDashboardData();
});

final managerDashboardDataProvider = FutureProvider<ManagerDashboardData>((ref) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(dashboardRepositoryProvider);
  return await repo.getManagerDashboardData();
});
