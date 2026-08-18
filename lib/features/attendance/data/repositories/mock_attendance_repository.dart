import 'dart:async';
import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';
import 'package:hrms_app/features/attendance/domain/repositories/attendance_repository.dart';

// TODO: SupabaseAttendanceRepository not yet implemented
class MockAttendanceRepository implements AttendanceRepository {
  AttendanceRecordModel _todayRecord = AttendanceRecordModel(
    id: 'att_today',
    date: DateTime.now(),
    checkInTime: null,
    checkOutTime: null,
    workingHours: '0h 0m',
    status: AttendanceStatus.absent,
    shiftName: 'General Shift',
    shiftTiming: '09:00 AM - 06:00 PM',
    location: 'Office HQ Verified',
  );

  final List<AttendanceCorrectionRequest> _correctionRequests = [
    AttendanceCorrectionRequest(
      id: 'cr_101',
      date: DateTime.now().subtract(const Duration(days: 4)),
      correctionType: 'Forgot Check In',
      requestedCheckIn: '09:00 AM',
      requestedCheckOut: '06:00 PM',
      reason: 'Biometric device network failure at reception.',
      status: CorrectionStatus.pending,
      submittedDate: DateTime.now().subtract(const Duration(days: 1)),
    ),
    AttendanceCorrectionRequest(
      id: 'cr_100',
      date: DateTime.now().subtract(const Duration(days: 12)),
      correctionType: 'Incorrect Timing',
      requestedCheckIn: '09:05 AM',
      requestedCheckOut: '06:15 PM',
      reason: 'System logged check-out early due to server restart.',
      status: CorrectionStatus.approved,
      submittedDate: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  @override
  Future<AttendanceRecordModel> getTodayAttendance() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _todayRecord;
  }

  @override
  Future<List<AttendanceRecordModel>> getAttendanceHistory({DateTime? month}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final now = month ?? DateTime.now();

    return [
      _todayRecord,
      AttendanceRecordModel(
        id: 'att_1',
        date: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1)),
        checkInTime: '09:04 AM',
        checkOutTime: '06:12 PM',
        workingHours: '9h 08m',
        status: AttendanceStatus.present,
      ),
      AttendanceRecordModel(
        id: 'att_2',
        date: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 2)),
        checkInTime: '09:35 AM',
        checkOutTime: '06:05 PM',
        workingHours: '8h 30m',
        status: AttendanceStatus.late,
        lateByMinutes: 35,
      ),
      AttendanceRecordModel(
        id: 'att_3',
        date: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 3)),
        checkInTime: null,
        checkOutTime: null,
        workingHours: '0h 0m',
        status: AttendanceStatus.onLeave,
      ),
      AttendanceRecordModel(
        id: 'att_4',
        date: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 4)),
        checkInTime: '09:01 AM',
        checkOutTime: '06:00 PM',
        workingHours: '8h 59m',
        status: AttendanceStatus.present,
      ),
      AttendanceRecordModel(
        id: 'att_5',
        date: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 5)),
        checkInTime: '09:10 AM',
        checkOutTime: '06:10 PM',
        workingHours: '9h 00m',
        status: AttendanceStatus.present,
      ),
      AttendanceRecordModel(
        id: 'att_6',
        date: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6)),
        checkInTime: null,
        checkOutTime: null,
        workingHours: '0h 0m',
        status: AttendanceStatus.weeklyOff,
      ),
    ];
  }

  @override
  Future<AttendanceSummaryData> getMonthlySummary({DateTime? month}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const AttendanceSummaryData(
      presentDays: 18,
      absentDays: 1,
      lateDays: 2,
      leaveDays: 1,
      totalWorkingHoursFormatted: '162h 45m',
    );
  }

  @override
  Future<AttendanceRecordModel> checkIn() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} AM';

    _todayRecord = AttendanceRecordModel(
      id: 'att_today',
      date: now,
      checkInTime: timeStr,
      checkOutTime: null,
      workingHours: 'In progress',
      status: AttendanceStatus.present,
      shiftName: 'General Shift',
      shiftTiming: '09:00 AM - 06:00 PM',
      location: 'Office HQ Verified',
    );
    return _todayRecord;
  }

  @override
  Future<AttendanceRecordModel> checkOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} PM';

    _todayRecord = AttendanceRecordModel(
      id: 'att_today',
      date: now,
      checkInTime: _todayRecord.checkInTime ?? '09:00 AM',
      checkOutTime: timeStr,
      workingHours: '8h 45m',
      status: AttendanceStatus.present,
      shiftName: 'General Shift',
      shiftTiming: '09:00 AM - 06:00 PM',
      location: 'Office HQ Verified',
    );
    return _todayRecord;
  }

  @override
  Future<AttendanceCorrectionRequest> submitCorrectionRequest(AttendanceCorrectionRequest request) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _correctionRequests.insert(0, request);
    return request;
  }

  @override
  Future<List<AttendanceCorrectionRequest>> getCorrectionRequests() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_correctionRequests);
  }
}
