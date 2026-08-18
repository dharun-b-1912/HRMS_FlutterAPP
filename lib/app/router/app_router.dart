import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'route_names.dart';
import '../config/app_config.dart';
import '../shell/main_shell_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/providers/test_account_provider.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/employee/presentation/screens/profile_screen.dart';
import '../../features/employee/presentation/screens/requests_screen.dart';
import '../../features/menu/presentation/screens/menu_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/switch_test_account_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/attendance/presentation/screens/attendance_screen.dart';
import '../../features/leave/presentation/screens/leave_screen.dart';
import '../../features/payroll/presentation/screens/payroll_screen.dart';
import '../../features/documents/presentation/screens/documents_screen.dart';
import '../../features/performance/presentation/screens/performance_screen.dart';
import '../../features/learning/domain/models/learning_model.dart';
import '../../features/learning/presentation/screens/learning_screen.dart';
import '../../features/learning/presentation/screens/course_detail_screen.dart';
import '../../features/communication/domain/models/communication_model.dart';
import '../../features/communication/presentation/screens/communication_screen.dart';
import '../../features/communication/presentation/screens/announcement_detail_screen.dart';
import '../../features/manager/domain/models/team_member_model.dart';
import '../../features/manager/presentation/screens/team_screen.dart';
import '../../features/manager/presentation/screens/team_member_detail_screen.dart';
import '../../features/manager/presentation/screens/leave_requests_screen.dart';
import '../../features/team/presentation/screens/team_attendance_screen.dart';
import '../../features/team/presentation/screens/team_leave_screen.dart';
import '../../features/team/presentation/screens/team_tasks_screen.dart';
import '../../features/team/presentation/screens/team_performance_screen.dart';
import '../../features/team/presentation/screens/team_training_screen.dart';
import '../../features/team/presentation/screens/team_communication_screen.dart';
import '../../features/team/presentation/screens/team_reports_screen.dart';
import '../../features/hr/presentation/screens/org_directory_screen.dart';
import '../../features/hr/presentation/screens/announcements_composer_screen.dart';
import '../../features/hr/presentation/screens/org_overview_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authNotifierProvider.notifier);
  final testNotifier = ref.watch(testAccountNotifierProvider.notifier);

  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: Listenable.merge([
      GoRouterRefreshStream(authNotifier.stream),
      GoRouterRefreshStream(testNotifier.stream),
    ]),
    redirect: (BuildContext context, GoRouterState state) {
      final authState = ref.read(authNotifierProvider);

      // DEVELOPMENT MODE BYPASS: If mock data / dev mode is enabled
      if (AppConfig.current.enableMockData) {
        final isSplashOrRoot = state.matchedLocation == RouteNames.splash || state.matchedLocation == '/';
        if (isSplashOrRoot) {
          return RouteNames.dashboard;
        }
        return null;
      }

      // PRODUCTION MODE AUTH GUARDS
      final isLoggingIn = state.matchedLocation == RouteNames.login ||
          state.matchedLocation == RouteNames.forgotPassword ||
          state.matchedLocation == RouteNames.splash;

      if (authState.status == AuthStatus.uninitialized || authState.status == AuthStatus.loading) {
        return null;
      }

      if (!authState.isAuthenticated) {
        return isLoggingIn ? null : RouteNames.login;
      }

      if (isLoggingIn && authState.status == AuthStatus.authenticated) {
        return RouteNames.dashboard;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // Single Unified StatefulShellRoute for all roles (5 branches)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.dashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          // Branch 1: Attendance (Work)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.attendance,
                builder: (context, state) => const AttendanceScreen(),
              ),
            ],
          ),
          // Branch 2: Menu Hub
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.menu,
                builder: (context, state) => const MenuScreen(),
              ),
            ],
          ),
          // Branch 5: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // ESS & Subroutes
      GoRoute(
        path: RouteNames.leave,
        builder: (context, state) => const LeaveScreen(),
      ),
      GoRoute(
        path: RouteNames.payroll,
        builder: (context, state) => const PayrollScreen(),
      ),
      GoRoute(
        path: RouteNames.documents,
        builder: (context, state) => const DocumentsScreen(),
      ),
      GoRoute(
        path: RouteNames.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.switchTestAccount,
        builder: (context, state) => const SwitchTestAccountScreen(),
      ),
      GoRoute(
        path: RouteNames.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: RouteNames.requests,
        builder: (context, state) => const RequestsScreen(),
      ),

      // Performance, Learning & Communication Subroutes
      GoRoute(
        path: RouteNames.performance,
        builder: (context, state) => const PerformanceScreen(),
      ),
      GoRoute(
        path: RouteNames.learning,
        builder: (context, state) => const LearningScreen(),
      ),
      GoRoute(
        path: RouteNames.learningDetail,
        builder: (context, state) {
          final course = state.extra is LearningCourse
              ? state.extra as LearningCourse
              : LearningCourse.defaultCourse;
          return CourseDetailScreen(course: course);
        },
      ),
      GoRoute(
        path: RouteNames.communication,
        builder: (context, state) => const CommunicationScreen(),
      ),
      GoRoute(
        path: RouteNames.communicationDetail,
        builder: (context, state) {
          final item = state.extra as CommunicationItem;
          return AnnouncementDetailScreen(item: item);
        },
      ),

      // Team Management Subroutes
      GoRoute(
        path: RouteNames.managerTeam,
        builder: (context, state) => const TeamScreen(),
      ),
      GoRoute(
        path: RouteNames.teamMemberDetail,
        builder: (context, state) {
          final member = state.extra is TeamMemberModel
              ? state.extra as TeamMemberModel
              : TeamMemberModel.defaultMember;
          return TeamMemberDetailScreen(member: member);
        },
      ),
      GoRoute(
        path: RouteNames.managerLeaveRequests,
        builder: (context, state) => const LeaveRequestsScreen(),
      ),
      GoRoute(
        path: RouteNames.teamAttendance,
        builder: (context, state) => const TeamAttendanceScreen(),
      ),
      GoRoute(
        path: RouteNames.teamLeave,
        builder: (context, state) => const TeamLeaveScreen(),
      ),
      GoRoute(
        path: RouteNames.teamTasks,
        builder: (context, state) => const TeamTasksScreen(),
      ),
      GoRoute(
        path: RouteNames.teamPerformance,
        builder: (context, state) => const TeamPerformanceScreen(),
      ),
      GoRoute(
        path: RouteNames.teamTraining,
        builder: (context, state) => const TeamTrainingScreen(),
      ),
      GoRoute(
        path: RouteNames.teamCommunication,
        builder: (context, state) => const TeamCommunicationScreen(),
      ),
      GoRoute(
        path: RouteNames.teamReports,
        builder: (context, state) => const TeamReportsScreen(),
      ),

      // HR Tools Subroutes
      GoRoute(
        path: RouteNames.orgDirectory,
        builder: (context, state) => const OrgDirectoryScreen(),
      ),
      GoRoute(
        path: RouteNames.announcementsComposer,
        builder: (context, state) => const AnnouncementsComposerScreen(),
      ),
      GoRoute(
        path: RouteNames.orgOverview,
        builder: (context, state) => const OrgOverviewScreen(),
      ),
    ],
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    stream.listen((_) => notifyListeners());
  }
}
