import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/communication/domain/models/communication_model.dart';
import 'package:hrms_app/features/communication/domain/repositories/communication_repository.dart';
import 'package:hrms_app/features/communication/data/repositories/mock_communication_repository.dart';
import 'package:hrms_app/features/communication/data/repositories/supabase_communication_repository.dart';

final communicationRepositoryProvider = Provider<CommunicationRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockCommunicationRepository();
  }
  return SupabaseCommunicationRepository();
});

final communicationFeedProvider = FutureProvider<List<CommunicationItem>>((ref) async {
  // Invalidate when switching active test account
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(communicationRepositoryProvider);
  return await repo.getCommunicationFeed();
});

final communicationCategoryFilterProvider = StateProvider<CommunicationCategory>((ref) => CommunicationCategory.all);
