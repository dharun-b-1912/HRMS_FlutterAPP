import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import '../../domain/models/document_model.dart';
import '../../domain/repositories/document_repository.dart';
import '../../data/repositories/mock_document_repository.dart';
import '../../data/repositories/supabase_document_repository.dart';

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockDocumentRepository();
  }
  return SupabaseDocumentRepository();
});

final selectedDocumentCategoryProvider = StateProvider<String>((ref) => 'All');
final documentSearchQueryProvider = StateProvider<String>((ref) => '');

final employeeDocumentsProvider = FutureProvider<List<DocumentModel>>((ref) async {
  // Invalidate documents list automatically when test account or role switches
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));

  final repo = ref.watch(documentRepositoryProvider);
  final category = ref.watch(selectedDocumentCategoryProvider);
  final searchQuery = ref.watch(documentSearchQueryProvider);

  return await repo.getEmployeeDocuments(
    category: category,
    searchQuery: searchQuery,
  );
});

final documentDetailProvider = FutureProvider.family<DocumentModel?, String>((ref, id) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(documentRepositoryProvider);
  return await repo.getDocumentById(id);
});
