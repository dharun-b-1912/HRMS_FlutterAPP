import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/employee/presentation/screens/requests_screen.dart';

void main() {
  testWidgets('RequestsScreen renders categories grid, pending requests, and opens Submit Request modal', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: RequestsScreen(),
        ),
      ),
    );

    // Settle async loading
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Verify Requests Portal title is displayed
    expect(find.text('Requests Portal'), findsOneWidget);

    // Verify Categories Section
    expect(find.text('What do you need?'), findsOneWidget);
    expect(find.text('Attendance Regularization'), findsWidgets);
    expect(find.text('Work From Home'), findsWidgets);

    // Verify Pending Requests Section
    expect(find.text('Pending Requests (1)'), findsOneWidget);
    expect(find.text('Cancel Request'), findsOneWidget);

    // Verify New Request FAB button opens modal
    expect(find.text('New Request'), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Submit New Request form bottom sheet opened
    expect(find.text('Submit New Request'), findsOneWidget);
    expect(find.text('Submit Request'), findsOneWidget);
  });
}
