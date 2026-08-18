import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import '../../domain/models/learning_model.dart';
import '../../domain/repositories/learning_repository.dart';
import 'mock_learning_repository.dart';

class SupabaseLearningRepository implements LearningRepository {
  final Dio _dio;
  final MockLearningRepository _fallback;

  SupabaseLearningRepository([Dio? dio])
      : _dio = dio ?? Dio(),
        _fallback = MockLearningRepository();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<List<LearningCourse>> getAssignedCourses() async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.getAssignedCourses();
    }
    try {
      final response = await _dio.get('$_baseUrl/learning_items?select=*');
      final list = (response.data as List<dynamic>)
          .map((json) => LearningCourse.fromJson(json as Map<String, dynamic>))
          .toList();
      return list.isEmpty && AppConfig.current.enableMockData ? await _fallback.getAssignedCourses() : list;
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.getAssignedCourses();
      }
      rethrow;
    }
  }

  @override
  Future<LearningDataModel> getLearningData() async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.getLearningData();
    }
    try {
      final courses = await getAssignedCourses();
      final mockData = await _fallback.getLearningData();
      return LearningDataModel(
        courses: courses,
        certifications: mockData.certifications,
      );
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.getLearningData();
      }
      rethrow;
    }
  }

  @override
  Future<void> markCourseComplete(String courseId) async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.markCourseComplete(courseId);
    }
    try {
      await _dio.patch(
        '$_baseUrl/learning_items?id=eq.$courseId',
        data: {
          'status': 'Completed',
          'progress': 1.0,
          'completed_at': DateTime.now().toIso8601String(),
        },
      );
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.markCourseComplete(courseId);
      }
      rethrow;
    }
  }
}
