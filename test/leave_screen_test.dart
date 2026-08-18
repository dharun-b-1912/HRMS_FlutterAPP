import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/leave/presentation/screens/leave_screen.dart';

void main() {
  testWidgets('LeaveScreen renders leave balances, history logs, and opens Apply Leave modal', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: LeaveScreen(),
        ),
      ),
    );

    // Settle async loading
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Verify Leave Portal title is displayed
    expect(find.text('Leave Portal'), findsOneWidget);

    // Verify Leave Balances Section
    expect(find.text('Leave Balances'), findsOneWidget);
    expect(find.text('Casual Leave'), findsWidgets);
    expect(find.text('6.0 Days'), findsOneWidget);

    // Verify Pending Requests Section
    expect(find.text('Pending Requests (1)'), findsOneWidget);
    expect(find.text('Cancel Request'), findsOneWidget);

    // Verify Apply Leave FAB button exists and opens bottom sheet
    expect(find.text('Apply Leave'), findsWidgets);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Apply For Leave form bottom sheet opened
    expect(find.text('Apply For Leave'), findsOneWidget);
    expect(find.text('Submit Leave Application'), findsOneWidget);
  });
}
