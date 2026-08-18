abstract class ApiEndpoints {
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh-token';
  static const String profile = '/auth/me';

  static const String employeeDashboard = '/employee/dashboard';
  static const String attendance = '/attendance';
  static const String checkIn = '/attendance/check-in';
  static const String checkOut = '/attendance/check-out';
  
  static const String leaveRequests = '/leave/requests';
  static const String applyLeave = '/leave/apply';
  static const String leaveBalances = '/leave/balances';
  
  static const String payslips = '/payroll/payslips';
  static const String documents = '/documents';
  static const String notifications = '/notifications';

  static const String managerDashboard = '/manager/dashboard';
  static const String managerTeam = '/manager/team';
  static const String managerLeaveRequests = '/manager/leave/requests';
  static const String approveLeave = '/manager/leave/approve';
  static const String rejectLeave = '/manager/leave/reject';
}
