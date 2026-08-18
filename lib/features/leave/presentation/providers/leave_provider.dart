import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import '../../domain/models/leave_type_model.dart';
import '../../domain/models/leave_balance_model.dart';
import '../../domain/models/leave_request_model.dart';
import '../../domain/repositories/leave_repository.dart';
import '../../data/repositories/mock_leave_repository.dart';
import '../../data/repositories/supabase_leave_repository.dart';

final leaveRepositoryProvider = Provider<LeaveRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockLeaveRepository();
  }
  return SupabaseLeaveRepository();
});

final leaveTypesProvider = FutureProvider<List<LeaveTypeModel>>((ref) async {
  final repo = ref.watch(leaveRepositoryProvider);
  return await repo.getLeaveTypes();
});

final leaveBalancesProvider = FutureProvider<List<LeaveBalanceModel>>((ref) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(leaveRepositoryProvider);
  return await repo.getLeaveBalances();
});

final leaveRequestsProvider = FutureProvider<List<LeaveRequestModel>>((ref) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(leaveRepositoryProvider);
  return await repo.getLeaveRequests();
});

final pendingLeaveRequestsProvider = FutureProvider<List<LeaveRequestModel>>((ref) async {
  final requests = await ref.watch(leaveRequestsProvider.future);
  return requests.where((r) => r.status == LeaveStatus.pending).toList();
});
