import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/menu/presentation/screens/menu_screen.dart';
import 'package:hrms_app/shared/models/user_role.dart';

void main() {
  testWidgets('MenuScreen renders My Workspace for Employee role', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: MenuScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('MY WORKSPACE'), findsOneWidget);
    expect(find.text('Payroll & Payslips'), findsOneWidget);
    expect(find.text('My Requests'), findsOneWidget);
    expect(find.text('Company Documents'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);

    // HR Tools and Team Management should NOT be visible for employee role
    expect(find.text('HR TOOLS'), findsNothing);
    expect(find.text('TEAM MANAGEMENT'), findsNothing);
  });

  testWidgets('MenuScreen renders HR Tools for HR role', (WidgetTester tester) async {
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
          home: MenuScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('MY WORKSPACE'), findsOneWidget);
    expect(find.text('HR TOOLS'), findsOneWidget);
    expect(find.text('Org Directory'), findsOneWidget);
    expect(find.text('Post Announcement'), findsOneWidget);
    expect(find.text('Org Overview'), findsOneWidget);
  });
}
