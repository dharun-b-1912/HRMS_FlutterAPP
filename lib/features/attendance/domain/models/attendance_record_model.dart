enum AttendanceStatus {
  present,
  absent,
  onLeave,
  late,
  halfDay,
  holiday,
  weeklyOff;

  String get displayName {
    switch (this) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.onLeave:
        return 'On Leave';
      case AttendanceStatus.late:
        return 'Late';
      case AttendanceStatus.halfDay:
        return 'Half Day';
      case AttendanceStatus.holiday:
        return 'Holiday';
      case AttendanceStatus.weeklyOff:
        return 'Weekly Off';
    }
  }
}

class AttendanceRecordModel {
  final String id;
  final DateTime date;
  final String? checkInTime;
  final String? checkOutTime;
  final String workingHours;
  final AttendanceStatus status;
  final String shiftName;
  final String shiftTiming;
  final String location;
  final int lateByMinutes;

  const AttendanceRecordModel({
    required this.id,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.workingHours,
    required this.status,
    this.shiftName = 'General Shift',
    this.shiftTiming = '09:00 AM - 06:00 PM',
    this.location = 'Office HQ',
    this.lateByMinutes = 0,
  });
}

enum CorrectionStatus {
  pending,
  approved,
  rejected;

  String get displayName {
    switch (this) {
      case CorrectionStatus.pending:
        return 'Pending';
      case CorrectionStatus.approved:
        return 'Approved';
      case CorrectionStatus.rejected:
        return 'Rejected';
    }
  }
}

class AttendanceCorrectionRequest {
  final String id;
  final DateTime date;
  final String correctionType; // e.g. "Forgot Check In", "Forgot Check Out", "Incorrect Timing"
  final String requestedCheckIn;
  final String requestedCheckOut;
  final String reason;
  final CorrectionStatus status;
  final DateTime submittedDate;

  const AttendanceCorrectionRequest({
    required this.id,
    required this.date,
    required this.correctionType,
    required this.requestedCheckIn,
    required this.requestedCheckOut,
    required this.reason,
    required this.status,
    required this.submittedDate,
  });
}

class AttendanceSummaryData {
  final int presentDays;
  final int absentDays;
  final int lateDays;
  final int leaveDays;
  final String totalWorkingHoursFormatted;

  const AttendanceSummaryData({
    required this.presentDays,
    required this.absentDays,
    required this.lateDays,
    required this.leaveDays,
    required this.totalWorkingHoursFormatted,
  });
}
