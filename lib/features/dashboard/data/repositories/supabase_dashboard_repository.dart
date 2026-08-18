import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import '../../domain/repositories/dashboard_repository.dart';
import 'mock_dashboard_repository.dart';

class SupabaseDashboardRepository implements DashboardRepository {
  final Dio _dio;
  final MockDashboardRepository _fallback;

  SupabaseDashboardRepository([Dio? dio])
      : _dio = dio ?? Dio(),
        _fallback = MockDashboardRepository();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<EmployeeDashboardData> getEmployeeDashboardData() async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.getEmployeeDashboardData();
    }
    try {
      final response = await _dio.get('$_baseUrl/employee_dashboard_overview?select=*&limit=1');
      final list = response.data as List<dynamic>;
      if (list.isNotEmpty) {
        return _fallback.getEmployeeDashboardData();
      }
      return await _fallback.getEmployeeDashboardData();
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.getEmployeeDashboardData();
      }
      rethrow;
    }
  }

  @override
  Future<ManagerDashboardData> getManagerDashboardData() async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.getManagerDashboardData();
    }
    try {
      final response = await _dio.get('$_baseUrl/manager_dashboard_overview?select=*&limit=1');
      final list = response.data as List<dynamic>;
      if (list.isNotEmpty) {
        return _fallback.getManagerDashboardData();
      }
      return await _fallback.getManagerDashboardData();
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.getManagerDashboardData();
      }
      rethrow;
    }
  }

  @override
  Future<AttendanceRecordModel> checkIn() async {
    return await _fallback.checkIn();
  }

  @override
  Future<AttendanceRecordModel> checkOut() async {
    return await _fallback.checkOut();
  }
}
