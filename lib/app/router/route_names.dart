abstract class RouteNames {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';

  // Shared Shell Tab Routes (5 unified branches for all roles)
  static const String dashboard = '/app/dashboard';
  static const String attendance = '/app/attendance';
  static const String leave = '/app/leave';
  static const String menu = '/app/menu';
  static const String profile = '/app/profile';

  // Legacy route aliases pointing to unified dashboard
  static const String employeeDashboard = dashboard;
  static const String managerDashboard = dashboard;
  static const String hrDashboard = dashboard;
  static const String adminDashboard = dashboard;

  // ESS & Workspace Subroutes
  static const String payroll = '/app/payroll';
  static const String documents = '/app/documents';
  static const String settings = '/app/settings';
  static const String notifications = '/app/notifications';
  static const String requests = '/app/requests';
  static const String switchTestAccount = '/settings/switch-account';

  // ESS Feature Subroutes
  static const String performance = '/app/performance';
  static const String learning = '/app/learning';
  static const String learningDetail = '/app/learning/detail';
  static const String communication = '/app/communication';
  static const String communicationDetail = '/app/communications/detail';

  // Team Management Subroutes
  static const String managerTeam = '/manager/team';
  static const String teamMemberDetail = '/manager/team/detail';
  static const String managerLeaveRequests = '/manager/leave-requests';
  static const String managerRequests = '/manager/requests';
  static const String teamAttendance = '/team/attendance';
  static const String teamLeave = '/team/leave';
  static const String teamTasks = '/team/tasks';
  static const String teamPerformance = '/team/performance';
  static const String teamTraining = '/team/training';
  static const String teamCommunication = '/team/communication';
  static const String teamReports = '/team/reports';

  // HR Tools Subroutes
  static const String orgDirectory = '/hr/org-directory';
  static const String announcementsComposer = '/hr/announcements-composer';
  static const String orgOverview = '/hr/org-overview';
}
