import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/dashboard/presentation/widgets/team_view_content.dart';
import 'package:hrms_app/features/menu/presentation/screens/menu_screen.dart';
import 'package:hrms_app/features/team/presentation/screens/team_reports_screen.dart';
import 'package:hrms_app/shared/models/user_role.dart';

void main() {
  testWidgets('TeamViewContent renders Team Command Center, 6-stat live grid, and preview cards', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: Scaffold(body: TeamViewContent()),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('TEAM WORKSPACE'), findsOneWidget);
    expect(find.text('Team Command Center'), findsOneWidget);
    expect(find.text('Live Operations'), findsOneWidget);
    expect(find.text('Total Members'), findsOneWidget);
    expect(find.text('Needs Your Attention'), findsOneWidget);
    expect(find.text('Team Attendance'), findsOneWidget);
    expect(find.text('Upcoming Leave'), findsOneWidget);
  });

  testWidgets('MenuScreen shows 8 team items for Team Lead role and 9 items for Manager role', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    final container = ProviderContainer(
      overrides: [
        localStorageServiceProvider.overrideWithValue(localStorageService),
      ],
    );

    // Set role to Team Lead
    await container.read(testAccountNotifierProvider.notifier).switchAccount(UserRole.teamLead);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: MenuScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('My Team'), findsOneWidget);
    expect(find.text('Team Attendance'), findsOneWidget);
    expect(find.text('Team Leave'), findsOneWidget);
    expect(find.text('Approval Center'), findsOneWidget);
    expect(find.text('Team Tasks'), findsOneWidget);
    expect(find.text('Performance'), findsOneWidget);
    expect(find.text('Team Training'), findsOneWidget);
    expect(find.text('Communication'), findsWidgets);
    // Team Reports should NOT be visible for Team Lead
    expect(find.text('Team Reports'), findsNothing);

    // Switch role to Manager
    await container.read(testAccountNotifierProvider.notifier).switchAccount(UserRole.manager);
    await tester.pumpAndSettle();

    // Team Reports SHOULD now be visible for Manager
    expect(find.text('Team Reports'), findsOneWidget);
  });

  testWidgets('TeamReportsScreen allows Manager and renders fl_chart analytics', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    final container = ProviderContainer(
      overrides: [
        localStorageServiceProvider.overrideWithValue(localStorageService),
      ],
    );

    await container.read(testAccountNotifierProvider.notifier).switchAccount(UserRole.manager);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: TeamReportsScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Export Report'), findsOneWidget);
    expect(find.text('Monthly Attendance Trend (%)'), findsOneWidget);
    expect(find.text('Leave Types Distribution (Days Used)'), findsOneWidget);
  });
}
