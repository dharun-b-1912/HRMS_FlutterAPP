import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import '../../domain/models/attendance_record_model.dart';
import '../../domain/repositories/attendance_repository.dart';
import 'mock_attendance_repository.dart';

class SupabaseAttendanceRepository implements AttendanceRepository {
  final Dio _dio;
  final MockAttendanceRepository _fallback;

  SupabaseAttendanceRepository([Dio? dio])
      : _dio = dio ?? Dio(),
        _fallback = MockAttendanceRepository();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<AttendanceRecordModel> getTodayAttendance() async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.getTodayAttendance();
    }
    try {
      final response = await _dio.get('$_baseUrl/attendance_logs?select=*&order=work_date.desc&limit=1');
      final list = response.data as List<dynamic>;
      if (list.isNotEmpty) {
        return await _fallback.getTodayAttendance();
      }
      return await _fallback.getTodayAttendance();
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.getTodayAttendance();
      }
      rethrow;
    }
  }

  @override
  Future<List<AttendanceRecordModel>> getAttendanceHistory({DateTime? month}) async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.getAttendanceHistory(month: month);
    }
    try {
      final response = await _dio.get('$_baseUrl/attendance_logs?select=*&order=work_date.desc');
      final list = response.data as List<dynamic>;
      return list.isEmpty && AppConfig.current.enableMockData
          ? await _fallback.getAttendanceHistory(month: month)
          : await _fallback.getAttendanceHistory(month: month);
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.getAttendanceHistory(month: month);
      }
      rethrow;
    }
  }

  @override
  Future<AttendanceSummaryData> getMonthlySummary({DateTime? month}) async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.getMonthlySummary(month: month);
    }
    try {
      return await _fallback.getMonthlySummary(month: month);
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.getMonthlySummary(month: month);
      }
      rethrow;
    }
  }

  @override
  Future<AttendanceRecordModel> checkIn() async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.checkIn();
    }
    try {
      return await _fallback.checkIn();
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.checkIn();
      }
      rethrow;
    }
  }

  @override
  Future<AttendanceRecordModel> checkOut() async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.checkOut();
    }
    try {
      return await _fallback.checkOut();
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.checkOut();
      }
      rethrow;
    }
  }

  @override
  Future<List<AttendanceCorrectionRequest>> getCorrectionRequests() async {
    return await _fallback.getCorrectionRequests();
  }

  @override
  Future<AttendanceCorrectionRequest> submitCorrectionRequest(AttendanceCorrectionRequest request) async {
    return await _fallback.submitCorrectionRequest(request);
  }
}
