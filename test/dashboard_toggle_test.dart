import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:hrms_app/features/dashboard/presentation/widgets/personal_dashboard_view.dart';
import 'package:hrms_app/shared/models/user_role.dart';

void main() {
  testWidgets('DashboardScreen for Manager renders Team View initially and switches to My View when toggle is tapped', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    final container = ProviderContainer(
      overrides: [
        localStorageServiceProvider.overrideWithValue(localStorageService),
      ],
    );

    // Set active test account role to Manager
    await container.read(testAccountNotifierProvider.notifier).switchAccount(UserRole.manager);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: DashboardScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Verify initial Team View
    expect(find.text("Team Attendance"), findsOneWidget);
    expect(find.text('My View'), findsOneWidget);

    // Tap "My View" option 2 key
    await tester.tap(find.byKey(const Key('segmented_toggle_option_2')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Verify PersonalDashboardView is in the tree
    expect(find.byType(PersonalDashboardView), findsOneWidget);
    expect(find.text('Shift Status'), findsOneWidget);
  });

  testWidgets('DashboardScreen for HR renders Org View initially and switches to My View', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    final container = ProviderContainer(
      overrides: [
        localStorageServiceProvider.overrideWithValue(localStorageService),
      ],
    );

    await container.read(testAccountNotifierProvider.notifier).switchAccount(UserRole.hr);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: DashboardScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Verify initial Org View
    expect(find.text('Team Command Center'), findsOneWidget);

    // Tap "My View" option 2 key
    await tester.tap(find.byKey(const Key('segmented_toggle_option_2')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(PersonalDashboardView), findsOneWidget);
    expect(find.text('Shift Status'), findsOneWidget);
  });
}
