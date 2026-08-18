import '../models/performance_model.dart';

abstract class PerformanceRepository {
  Future<PerformanceDataModel> getPerformanceData();
  Future<void> updateGoalProgress(String goalId, double progress);
  Future<void> submitSelfReview(String cycleId, String achievements, String challenges, String learnings);
}
