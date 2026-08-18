import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/payroll/presentation/screens/payroll_screen.dart';

void main() {
  testWidgets('PayrollScreen renders salary overview card, latest payslip card, and payslip history list', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: PayrollScreen(),
        ),
      ),
    );

    // Settle async loading
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Verify Payroll & Payslips title is displayed
    expect(find.text('Payroll & Payslips'), findsOneWidget);

    // Verify Current Salary Overview Hero Card Net Pay KPI
    expect(find.text('₹45,000'), findsWidgets);

    // Verify Current Period Breakdown
    expect(find.text('Current Period Breakdown'), findsOneWidget);
    expect(find.text('Basic Salary'), findsOneWidget);

    // Verify Payslip History Logs
    expect(find.text('Payslip History'), findsOneWidget);
    expect(find.text('July 2026'), findsOneWidget);
    expect(find.text('June 2026'), findsOneWidget);
  });
}
