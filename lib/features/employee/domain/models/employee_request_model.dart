enum RequestType {
  attendanceRegularization,
  workFromHome,
  hrGeneral,
  overtime,
  expense,
  travel,
  document;

  String get displayName {
    switch (this) {
      case RequestType.attendanceRegularization:
        return 'Attendance Regularization';
      case RequestType.workFromHome:
        return 'Work From Home';
      case RequestType.hrGeneral:
        return 'HR / General Request';
      case RequestType.overtime:
        return 'Overtime Claim';
      case RequestType.expense:
        return 'Expense Reimbursement';
      case RequestType.travel:
        return 'Travel Request';
      case RequestType.document:
        return 'Document Request';
    }
  }

  static RequestType fromString(String value) {
    switch (value.toUpperCase()) {
      case 'ATTENDANCE_REGULARIZATION':
        return RequestType.attendanceRegularization;
      case 'WFH':
      case 'WORK_FROM_HOME':
        return RequestType.workFromHome;
      case 'OVERTIME':
        return RequestType.overtime;
      case 'EXPENSE':
        return RequestType.expense;
      case 'TRAVEL':
        return RequestType.travel;
      case 'DOCUMENT':
        return RequestType.document;
      default:
        return RequestType.hrGeneral;
    }
  }

  String toDbString() {
    switch (this) {
      case RequestType.attendanceRegularization:
        return 'ATTENDANCE_REGULARIZATION';
      case RequestType.workFromHome:
        return 'WFH';
      case RequestType.hrGeneral:
        return 'HR_GENERAL';
      case RequestType.overtime:
        return 'OVERTIME';
      case RequestType.expense:
        return 'EXPENSE';
      case RequestType.travel:
        return 'TRAVEL';
      case RequestType.document:
        return 'DOCUMENT';
    }
  }
}

enum RequestStatus {
  pending,
  approved,
  rejected,
  cancelled;

  String get displayName {
    switch (this) {
      case RequestStatus.pending:
        return 'Pending';
      case RequestStatus.approved:
        return 'Approved';
      case RequestStatus.rejected:
        return 'Rejected';
      case RequestStatus.cancelled:
        return 'Cancelled';
    }
  }

  static RequestStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'APPROVED':
        return RequestStatus.approved;
      case 'REJECTED':
        return RequestStatus.rejected;
      case 'CANCELLED':
        return RequestStatus.cancelled;
      default:
        return RequestStatus.pending;
    }
  }
}

class EmployeeRequestModel {
  final String id;
  final String companyId;
  final String employeeId;
  final String employeeName;
  final RequestType requestType;
  final String title;
  final String description;
  final RequestStatus status;
  final String priority;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? amount;
  final String? attachmentPath;
  final DateTime submittedAt;
  final String? rejectionReason;

  EmployeeRequestModel({
    required this.id,
    this.companyId = 'TEST-COMPANY-001',
    this.employeeId = 'EMP001',
    required this.employeeName,
    required this.requestType,
    required this.title,
    required this.description,
    required this.status,
    this.priority = 'MEDIUM',
    this.startDate,
    this.endDate,
    this.amount,
    this.attachmentPath,
    DateTime? submittedAt,
    this.rejectionReason,
  }) : submittedAt = submittedAt ?? startDate ?? DateTime.now();

  factory EmployeeRequestModel.fromJson(Map<String, dynamic> json) {
    return EmployeeRequestModel(
      id: json['id'] as String,
      companyId: json['company_id'] as String? ?? '',
      employeeId: json['employee_id'] as String? ?? '',
      employeeName: json['employee_name'] as String? ?? 'Employee',
      requestType: RequestType.fromString(json['request_type'] as String? ?? ''),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: RequestStatus.fromString(json['status'] as String? ?? 'PENDING'),
      priority: json['priority'] as String? ?? 'MEDIUM',
      startDate: json['start_date'] != null ? DateTime.parse(json['start_date'] as String) : null,
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date'] as String) : null,
      amount: (json['amount'] as num?)?.toDouble(),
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
      'request_type': requestType.toDbString(),
      'title': title,
      'description': description,
      'status': status.displayName.toUpperCase(),
      'priority': priority,
      'start_date': startDate?.toIso8601String().split('T')[0],
      'end_date': endDate?.toIso8601String().split('T')[0],
      'amount': amount,
      'attachment_path': attachmentPath,
    };
  }

  EmployeeRequestModel copyWith({
    RequestStatus? status,
  }) {
    return EmployeeRequestModel(
      id: id,
      companyId: companyId,
      employeeId: employeeId,
      employeeName: employeeName,
      requestType: requestType,
      title: title,
      description: description,
      status: status ?? this.status,
      priority: priority,
      startDate: startDate,
      endDate: endDate,
      amount: amount,
      attachmentPath: attachmentPath,
      submittedAt: submittedAt,
      rejectionReason: rejectionReason,
    );
  }
}
