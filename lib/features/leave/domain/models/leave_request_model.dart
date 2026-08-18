enum LeaveStatus {
  pending,
  approved,
  rejected,
  cancelled;

  String get displayName {
    switch (this) {
      case LeaveStatus.pending:
        return 'Pending';
      case LeaveStatus.approved:
        return 'Approved';
      case LeaveStatus.rejected:
        return 'Rejected';
      case LeaveStatus.cancelled:
        return 'Cancelled';
    }
  }

  static LeaveStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'APPROVED':
        return LeaveStatus.approved;
      case 'REJECTED':
        return LeaveStatus.rejected;
      case 'CANCELLED':
        return LeaveStatus.cancelled;
      default:
        return LeaveStatus.pending;
    }
  }
}

enum LeaveDayType {
  fullDay,
  halfDay;

  String get displayName {
    switch (this) {
      case LeaveDayType.fullDay:
        return 'Full Day';
      case LeaveDayType.halfDay:
        return 'Half Day';
    }
  }
}

enum HalfDayPeriod {
  firstHalf,
  secondHalf;

  String get displayName {
    switch (this) {
      case HalfDayPeriod.firstHalf:
        return 'First Half (09:00 AM - 01:30 PM)';
      case HalfDayPeriod.secondHalf:
        return 'Second Half (01:30 PM - 06:00 PM)';
    }
  }
}

class LeaveRequestModel {
  final String id;
  final String companyId;
  final String employeeId;
  final String employeeName;
  final String leaveTypeId;
  final String leaveType;
  final DateTime startDate;
  final DateTime endDate;
  final LeaveDayType dayType;
  final HalfDayPeriod? halfDayPeriod;
  final double daysCount;
  final String reason;
  final LeaveStatus status;
  final String? attachmentPath;
  final DateTime submittedAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final DateTime? cancelledAt;
  final String? rejectionReason;

  const LeaveRequestModel({
    required this.id,
    this.companyId = 'TEST-COMPANY-001',
    this.employeeId = 'EMP001',
    required this.employeeName,
    this.leaveTypeId = 'lt_101',
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    this.dayType = LeaveDayType.fullDay,
    this.halfDayPeriod,
    required this.daysCount,
    required this.reason,
    required this.status,
    this.attachmentPath,
    DateTime? submittedAt,
    this.approvedAt,
    this.rejectedAt,
    this.cancelledAt,
    this.rejectionReason,
  }) : submittedAt = submittedAt ?? startDate;

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    return LeaveRequestModel(
      id: json['id'] as String,
      companyId: json['company_id'] as String? ?? '',
      employeeId: json['employee_id'] as String? ?? '',
      employeeName: json['employee_name'] as String? ?? 'Employee',
      leaveTypeId: json['leave_type_id'] as String? ?? '',
      leaveType: json['leave_type_name'] as String? ?? 'Casual Leave',
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      dayType: json['day_type'] == 'HALF_DAY' ? LeaveDayType.halfDay : LeaveDayType.fullDay,
      halfDayPeriod: json['half_day_period'] == 'FIRST_HALF'
          ? HalfDayPeriod.firstHalf
          : (json['half_day_period'] == 'SECOND_HALF' ? HalfDayPeriod.secondHalf : null),
      daysCount: (json['requested_days'] as num?)?.toDouble() ?? 1.0,
      reason: json['reason'] as String? ?? '',
      status: LeaveStatus.fromString(json['status'] as String? ?? 'PENDING'),
      attachmentPath: json['attachment_path'] as String?,
      submittedAt: json['submitted_at'] != null ? DateTime.parse(json['submitted_at'] as String) : DateTime.now(),
      rejectionReason: json['rejection_reason'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'employee_id': employeeId,
      'leave_type_id': leaveTypeId,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
      'day_type': dayType == LeaveDayType.halfDay ? 'HALF_DAY' : 'FULL_DAY',
      'half_day_period': halfDayPeriod == HalfDayPeriod.firstHalf
          ? 'FIRST_HALF'
          : (halfDayPeriod == HalfDayPeriod.secondHalf ? 'SECOND_HALF' : null),
      'requested_days': daysCount,
      'reason': reason,
      'status': status.displayName.toUpperCase(),
      'attachment_path': attachmentPath,
    };
  }

  LeaveRequestModel copyWith({
    LeaveStatus? status,
    DateTime? cancelledAt,
  }) {
    return LeaveRequestModel(
      id: id,
      companyId: companyId,
      employeeId: employeeId,
      employeeName: employeeName,
      leaveTypeId: leaveTypeId,
      leaveType: leaveType,
      startDate: startDate,
      endDate: endDate,
      dayType: dayType,
      halfDayPeriod: halfDayPeriod,
      daysCount: daysCount,
      reason: reason,
      status: status ?? this.status,
      attachmentPath: attachmentPath,
      submittedAt: submittedAt,
      approvedAt: approvedAt,
      rejectedAt: rejectedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      rejectionReason: rejectionReason,
    );
  }
}
