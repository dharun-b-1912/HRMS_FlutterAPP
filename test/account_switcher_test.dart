import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/employee/presentation/screens/profile_screen.dart';

void main() {
  testWidgets('ProfileScreen header tap opens AccountRoleSwitcherBottomSheet', (WidgetTester tester) async {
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

    // Verify initial Profile screen renders Arun Kumar (Default Employee)
    expect(find.text('Arun Kumar'), findsOneWidget);
    expect(find.text('Tap header to switch test role context'), findsOneWidget);

    // Tap profile header
    await tester.tap(find.text('Arun Kumar'));
    await tester.pumpAndSettle();

    // Verify Account Switcher bottom sheet opens with title and available accounts
    expect(find.text('Switch Account'), findsOneWidget);
    expect(find.text('Available Role Contexts'), findsOneWidget);
    expect(find.text('Karthik N.'), findsOneWidget); // Manager
  });
}
