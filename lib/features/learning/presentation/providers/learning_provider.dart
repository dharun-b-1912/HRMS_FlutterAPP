import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/learning/domain/models/learning_model.dart';
import 'package:hrms_app/features/learning/domain/repositories/learning_repository.dart';
import 'package:hrms_app/features/learning/data/repositories/mock_learning_repository.dart';
import 'package:hrms_app/features/learning/data/repositories/supabase_learning_repository.dart';

final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockLearningRepository();
  }
  return SupabaseLearningRepository();
});

final learningDataProvider = FutureProvider<LearningDataModel>((ref) async {
  // Auto-invalidate when test user changes
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(learningRepositoryProvider);
  return await repo.getLearningData();
});

final learningCoursesProvider = FutureProvider<List<LearningCourse>>((ref) async {
  final data = await ref.watch(learningDataProvider.future);
  return data.courses;
});
