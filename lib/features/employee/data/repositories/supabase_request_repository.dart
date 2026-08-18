import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import '../../domain/models/request_category_model.dart';
import '../../domain/models/employee_request_model.dart';
import '../../domain/repositories/request_repository.dart';
import 'mock_request_repository.dart';

class SupabaseRequestRepository implements RequestRepository {
  final Dio _dio;
  final MockRequestRepository _mockFallback;

  SupabaseRequestRepository([Dio? dio])
      : _dio = dio ?? Dio(),
        _mockFallback = MockRequestRepository();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<List<RequestCategoryModel>> getRequestCategories() async {
    return await _mockFallback.getRequestCategories();
  }

  @override
  Future<List<EmployeeRequestModel>> getEmployeeRequests() async {
    try {
      final response = await _dio.get('$_baseUrl/employee_requests?order=created_at.desc');
      final list = response.data as List<dynamic>;
      return list.map((json) => EmployeeRequestModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to load employee requests from database: ${e.toString()}');
    }
  }

  @override
  Future<EmployeeRequestModel> submitRequest(EmployeeRequestModel request) async {
    try {
      final response = await _dio.post('$_baseUrl/employee_requests', data: request.toJson());
      final json = response.data as Map<String, dynamic>;
      return EmployeeRequestModel.fromJson(json);
    } catch (e) {
      throw Exception('Unable to submit request: ${e.toString()}');
    }
  }

  @override
  Future<void> cancelRequest(String requestId) async {
    try {
      await _dio.patch('$_baseUrl/employee_requests?id=eq.$requestId', data: {
        'status': 'CANCELLED',
      });
    } catch (e) {
      throw Exception('Unable to cancel request: ${e.toString()}');
    }
  }
}
