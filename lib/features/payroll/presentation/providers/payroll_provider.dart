import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import '../../domain/models/payslip_model.dart';
import '../../domain/repositories/payroll_repository.dart';
import '../../data/repositories/mock_payroll_repository.dart';
import '../../data/repositories/supabase_payroll_repository.dart';

final payrollRepositoryProvider = Provider<PayrollRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockPayrollRepository();
  }
  return SupabasePayrollRepository();
});

final currentPayrollProvider = FutureProvider<PayslipModel?>((ref) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(payrollRepositoryProvider);
  return await repo.getCurrentPayroll();
});

final payslipsProvider = FutureProvider<List<PayslipModel>>((ref) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(payrollRepositoryProvider);
  return await repo.getPayslips();
});

final payslipDetailsProvider = FutureProvider.family<PayslipModel, String>((ref, id) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(payrollRepositoryProvider);
  return await repo.getPayslipDetails(id);
});
