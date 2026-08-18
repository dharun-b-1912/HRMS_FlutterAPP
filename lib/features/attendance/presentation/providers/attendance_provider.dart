import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import 'package:hrms_app/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:hrms_app/features/attendance/data/repositories/mock_attendance_repository.dart';
import 'package:hrms_app/features/attendance/data/repositories/supabase_attendance_repository.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockAttendanceRepository();
  }
  return SupabaseAttendanceRepository();
});

final todayAttendanceProvider = FutureProvider<AttendanceRecordModel>((ref) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(attendanceRepositoryProvider);
  return await repo.getTodayAttendance();
});

final attendanceHistoryProvider = FutureProvider.family<List<AttendanceRecordModel>, DateTime?>((ref, month) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(attendanceRepositoryProvider);
  return await repo.getAttendanceHistory(month: month);
});

final attendanceSummaryProvider = FutureProvider.family<AttendanceSummaryData, DateTime?>((ref, month) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(attendanceRepositoryProvider);
  return await repo.getMonthlySummary(month: month);
});

final correctionRequestsProvider = FutureProvider<List<AttendanceCorrectionRequest>>((ref) async {
  ref.watch(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId));
  final repo = ref.watch(attendanceRepositoryProvider);
  return await repo.getCorrectionRequests();
});
