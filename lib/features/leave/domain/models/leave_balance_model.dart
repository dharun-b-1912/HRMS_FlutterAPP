class LeaveBalanceModel {
  final String id;
  final String companyId;
  final String employeeId;
  final String leaveTypeId;
  final String leaveTypeName;
  final double allocatedDays;
  final double usedDays;
  final double pendingDays;
  final double availableDays;
  final int year;

  const LeaveBalanceModel({
    required this.id,
    required this.companyId,
    required this.employeeId,
    required this.leaveTypeId,
    required this.leaveTypeName,
    required this.allocatedDays,
    required this.usedDays,
    required this.pendingDays,
    required this.availableDays,
    required this.year,
  });

  factory LeaveBalanceModel.fromJson(Map<String, dynamic> json, {String? leaveTypeName}) {
    final allocated = (json['allocated_days'] as num?)?.toDouble() ?? 0.0;
    final used = (json['used_days'] as num?)?.toDouble() ?? 0.0;
    final pending = (json['pending_days'] as num?)?.toDouble() ?? 0.0;
    final available = (json['available_days'] as num?)?.toDouble() ?? (allocated - used - pending);

    return LeaveBalanceModel(
      id: json['id'] as String,
      companyId: json['company_id'] as String? ?? '',
      employeeId: json['employee_id'] as String? ?? '',
      leaveTypeId: json['leave_type_id'] as String? ?? '',
      leaveTypeName: leaveTypeName ?? json['leave_type_name'] as String? ?? 'Leave',
      allocatedDays: allocated,
      usedDays: used,
      pendingDays: pending,
      availableDays: available,
      year: json['year'] as int? ?? DateTime.now().year,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'employee_id': employeeId,
      'leave_type_id': leaveTypeId,
      'leave_type_name': leaveTypeName,
      'allocated_days': allocatedDays,
      'used_days': usedDays,
      'pending_days': pendingDays,
      'available_days': availableDays,
      'year': year,
    };
  }
}
