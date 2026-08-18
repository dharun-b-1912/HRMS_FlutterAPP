import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/employee/presentation/screens/profile_screen.dart';

void main() {
  testWidgets('ProfileScreen renders all 5 master sections with masked statutory identifiers', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: ProfileScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Section 1: Header
    expect(find.text('Arun Kumar'), findsOneWidget);
    expect(find.text('Present'), findsOneWidget);
    expect(find.text('Edit Info'), findsOneWidget);

    // Section 2: Employment Master Details
    expect(find.text('Employment Master Details'), findsOneWidget);
    expect(find.text('Employee Code'), findsOneWidget);
    expect(find.text('JCS-EMP-001'), findsOneWidget);
    expect(find.text('Reporting Manager'), findsOneWidget);

    // Section 3: Personal & Contact Information
    expect(find.text('Personal & Contact Information'), findsOneWidget);
    expect(find.text('arun.sharma@joycorp.in'), findsOneWidget);
    expect(find.text('Emergency Contact'), findsOneWidget);
    expect(find.textContaining('Sunita Sharma'), findsOneWidget);

    // Section 4: Bank & Statutory Identifiers (Pre-masked)
    expect(find.text('Bank & Statutory Identifiers'), findsOneWidget);
    expect(find.text('HDFC Bank Ltd'), findsOneWidget);
    expect(find.text('••••••••4492'), findsOneWidget);
    expect(find.text('•••••1234A'), findsOneWidget);
    expect(find.text('Request Change'), findsOneWidget);

    // Section 5: Assigned IT Hardware Assets
    expect(find.text('Assigned IT Hardware Assets'), findsOneWidget);
    expect(find.textContaining('MacBook Pro 16"'), findsOneWidget);
  });
}
