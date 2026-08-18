import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/dashboard/presentation/screens/dashboard_screen.dart';

void main() {
  testWidgets('DashboardScreen renders greeting block, shift time tracker, and ESS modules for employee role', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: DashboardScreen(),
        ),
      ),
    );

    // Settle async loading
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Verify Greeting Block
    expect(find.textContaining('Arun'), findsWidgets);

    // Verify Shift Status & Time Tracker
    expect(find.text('Shift Status'), findsOneWidget);
    expect(find.textContaining('Shift Time Tracker'), findsOneWidget);

    // Verify Leave Balance Breakdown Card
    expect(find.text('Leave Balance Breakdown'), findsOneWidget);

    // Verify Quick ESS Modules
    expect(find.text('Quick ESS Modules'), findsOneWidget);
    expect(find.text('Attendance'), findsWidgets);
    expect(find.text('Leave Portal'), findsWidgets);

    // Verify Holidays & Birthdays
    expect(find.text('Holidays & Birthdays'), findsOneWidget);
    expect(find.text('Independence Day'), findsOneWidget);
  });
}
