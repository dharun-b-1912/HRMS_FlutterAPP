import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/attendance/presentation/screens/attendance_screen.dart';

void main() {
  testWidgets('AttendanceScreen renders properly and handles tab switching', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: AttendanceScreen(),
        ),
      ),
    );

    // Pump to resolve initial async loading
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Verify Attendance Portal title is displayed
    expect(find.text('Attendance Portal'), findsOneWidget);

    // Verify Tab 1 (Today & Logs) content
    expect(find.text('Today & Logs'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Corrections'), findsOneWidget);

    // Tap Tab 2 (Calendar)
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();

    // Verify Calendar day headers exist (M, T, W, T, F, S, S)
    expect(find.text('M'), findsOneWidget);

    // Tap Tab 3 (Corrections)
    await tester.tap(find.text('Corrections'));
    await tester.pumpAndSettle();

    // Verify Corrections section exists
    expect(find.text('Submitted Requests (2)'), findsOneWidget);
  });
}
