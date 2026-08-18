import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import '../../domain/models/leave_type_model.dart';
import '../../domain/models/leave_balance_model.dart';
import '../../domain/models/leave_request_model.dart';
import '../../domain/repositories/leave_repository.dart';

class SupabaseLeaveRepository implements LeaveRepository {
  final Dio _dio;

  SupabaseLeaveRepository([Dio? dio]) : _dio = dio ?? Dio();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<List<LeaveTypeModel>> getLeaveTypes() async {
    try {
      final response = await _dio.get('$_baseUrl/leave_types?is_active=eq.true');
      final list = response.data as List<dynamic>;
      return list.map((json) => LeaveTypeModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to load leave types from database: ${e.toString()}');
    }
  }

  @override
  Future<List<LeaveBalanceModel>> getLeaveBalances() async {
    try {
      final response = await _dio.get('$_baseUrl/employee_leave_balances?select=*,leave_types(name)');
      final list = response.data as List<dynamic>;
      return list.map((json) {
        final map = json as Map<String, dynamic>;
        final leaveTypeName = map['leave_types'] != null ? map['leave_types']['name'] as String? : null;
        return LeaveBalanceModel.fromJson(map, leaveTypeName: leaveTypeName);
      }).toList();
    } catch (e) {
      throw Exception('Failed to load leave balances from database: ${e.toString()}');
    }
  }

  @override
  Future<List<LeaveRequestModel>> getLeaveRequests() async {
    try {
      final response = await _dio.get('$_baseUrl/leave_requests?order=submitted_at.desc');
      final list = response.data as List<dynamic>;
      return list.map((json) => LeaveRequestModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to load leave history from database: ${e.toString()}');
    }
  }

  @override
  Future<LeaveRequestModel> applyLeave(LeaveRequestModel request) async {
    try {
      final response = await _dio.post('$_baseUrl/leave_requests', data: request.toJson());
      final json = response.data as Map<String, dynamic>;
      return LeaveRequestModel.fromJson(json);
    } catch (e) {
      throw Exception('Unable to submit leave request: ${e.toString()}');
    }
  }

  @override
  Future<void> cancelLeave(String requestId) async {
    try {
      await _dio.patch('$_baseUrl/leave_requests?id=eq.$requestId', data: {
        'status': 'CANCELLED',
        'cancelled_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Unable to cancel leave request: ${e.toString()}');
    }
  }
}
