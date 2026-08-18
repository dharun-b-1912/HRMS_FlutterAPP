import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import '../../domain/models/performance_model.dart';
import '../../domain/repositories/performance_repository.dart';
import 'mock_performance_repository.dart';

class SupabasePerformanceRepository implements PerformanceRepository {
  final Dio _dio;
  final MockPerformanceRepository _mockFallback;

  SupabasePerformanceRepository([Dio? dio])
      : _dio = dio ?? Dio(),
        _mockFallback = MockPerformanceRepository();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<PerformanceDataModel> getPerformanceData() async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.getPerformanceData();
    }
    try {
      final response = await _dio.get('$_baseUrl/performance_goals?select=*');
      final list = response.data as List<dynamic>;
      final goals = list.map((json) => PerformanceGoal.fromJson(json as Map<String, dynamic>)).toList();
      final mockModel = await _mockFallback.getPerformanceData();
      return PerformanceDataModel(
        activeCycle: mockModel.activeCycle,
        goals: goals.isNotEmpty ? goals : mockModel.goals,
        pastReviews: mockModel.pastReviews,
        selfReview: mockModel.selfReview,
      );
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.getPerformanceData();
      }
      rethrow;
    }
  }

  @override
  Future<void> updateGoalProgress(String goalId, double progress) async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.updateGoalProgress(goalId, progress);
    }
    try {
      await _dio.patch(
        '$_baseUrl/performance_goals?id=eq.$goalId',
        data: {'progress': progress},
      );
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.updateGoalProgress(goalId, progress);
      }
      rethrow;
    }
  }

  @override
  Future<void> submitSelfReview(String cycleId, String achievements, String challenges, String learnings) async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.submitSelfReview(cycleId, achievements, challenges, learnings);
    }
    try {
      await _dio.post(
        '$_baseUrl/employee_feedback',
        data: {
          'cycle_id': cycleId,
          'achievements': achievements,
          'challenges': challenges,
          'learnings': learnings,
          'submitted_at': DateTime.now().toIso8601String(),
        },
      );
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.submitSelfReview(cycleId, achievements, challenges, learnings);
      }
      rethrow;
    }
  }
}
