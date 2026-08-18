import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/communication/presentation/screens/communication_screen.dart';

void main() {
  testWidgets('CommunicationScreen renders company updates, category filters, and important notice', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: CommunicationScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Verify App Bar & Summary Banner
    expect(find.text('Company Updates'), findsOneWidget);
    expect(find.text('Official Communications'), findsOneWidget);

    // Verify Important Notice Banner
    expect(find.text('IMPORTANT NOTICE'), findsOneWidget);
    expect(find.text('Updated Hybrid Work & Remote Allowance Policy 2026'), findsWidgets);

    // Verify Category Filters
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Policy').first, findsOneWidget);

    // Verify Announcement Items
    expect(find.text('Annual Health Check-Up Drive & Diagnostic Camps'), findsOneWidget);
  });
}
