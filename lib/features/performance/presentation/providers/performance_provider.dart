import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/performance/domain/models/performance_model.dart';
import 'package:hrms_app/features/performance/domain/repositories/performance_repository.dart';
import 'package:hrms_app/features/performance/data/repositories/mock_performance_repository.dart';
import 'package:hrms_app/features/performance/data/repositories/supabase_performance_repository.dart';

final performanceRepositoryProvider = Provider<PerformanceRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockPerformanceRepository();
  }
  return SupabasePerformanceRepository();
});

final performanceDataProvider = FutureProvider<PerformanceDataModel>((ref) async {
  // Watch test account notifier to invalidate performance data when switching active accounts
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));

  final repo = ref.watch(performanceRepositoryProvider);
  return await repo.getPerformanceData();
});
