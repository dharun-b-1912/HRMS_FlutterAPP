import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import '../../domain/models/request_category_model.dart';
import '../../domain/models/employee_request_model.dart';
import '../../domain/repositories/request_repository.dart';
import '../../data/repositories/mock_request_repository.dart';
import '../../data/repositories/supabase_request_repository.dart';

final requestRepositoryProvider = Provider<RequestRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockRequestRepository();
  }
  return SupabaseRequestRepository();
});

final requestCategoriesProvider = FutureProvider<List<RequestCategoryModel>>((ref) async {
  final repo = ref.watch(requestRepositoryProvider);
  return await repo.getRequestCategories();
});

final employeeRequestsProvider = FutureProvider<List<EmployeeRequestModel>>((ref) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(requestRepositoryProvider);
  return await repo.getEmployeeRequests();
});

final pendingRequestsProvider = FutureProvider<List<EmployeeRequestModel>>((ref) async {
  final requests = await ref.watch(employeeRequestsProvider.future);
  return requests.where((r) => r.status == RequestStatus.pending).toList();
});
