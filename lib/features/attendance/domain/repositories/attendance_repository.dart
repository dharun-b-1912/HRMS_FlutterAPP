import '../models/attendance_record_model.dart';

abstract class AttendanceRepository {
  Future<AttendanceRecordModel> getTodayAttendance();
  Future<List<AttendanceRecordModel>> getAttendanceHistory({DateTime? month});
  Future<AttendanceSummaryData> getMonthlySummary({DateTime? month});
  Future<AttendanceRecordModel> checkIn();
  Future<AttendanceRecordModel> checkOut();
  Future<AttendanceCorrectionRequest> submitCorrectionRequest(AttendanceCorrectionRequest request);
  Future<List<AttendanceCorrectionRequest>> getCorrectionRequests();
}
