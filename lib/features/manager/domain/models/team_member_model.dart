import 'package:hrms_app/features/attendance/domain/models/attendance_record_model.dart';

enum EmploymentStatus {
  active,
  probation,
  noticePeriod,
  onLeave;

  String get displayName => switch (this) {
        EmploymentStatus.active => 'Active',
        EmploymentStatus.probation => 'Probation',
        EmploymentStatus.noticePeriod => 'Notice Period',
        EmploymentStatus.onLeave => 'On Leave',
      };
}

class TeamMemberModel {
  final String id;
  final String name;
  final String employeeId;
  final String role;
  final String department;
  final String? avatarUrl;
  final String? profileImageUrl;
  final AttendanceStatus todayStatus;
  final EmploymentStatus employmentStatus;
  final String checkInTime;
  final DateTime joiningDate;
  final String email;
  final String phone;

  const TeamMemberModel({
    required this.id,
    required this.name,
    required this.employeeId,
    required this.role,
    required this.department,
    this.avatarUrl,
    this.profileImageUrl,
    required this.todayStatus,
    this.employmentStatus = EmploymentStatus.active,
    required this.checkInTime,
    required this.joiningDate,
    required this.email,
    required this.phone,
  });

  static final defaultMember = TeamMemberModel(
    id: 'emp_001',
    name: 'Arun Sharma',
    employeeId: 'EMP-1042',
    role: 'Senior Product Engineer',
    department: 'Engineering',
    todayStatus: AttendanceStatus.present,
    employmentStatus: EmploymentStatus.active,
    checkInTime: '08:52 AM',
    joiningDate: DateTime(2022, 3, 15),
    email: 'arun.sharma@workforceos.com',
    phone: '+91 98765 43210',
  );
}
