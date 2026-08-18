import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/notifications/presentation/screens/notifications_screen.dart';

void main() {
  testWidgets('NotificationsScreen renders inbox summary, date grouping, and notification items', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: NotificationsScreen(),
        ),
      ),
    );

    // Allow async repository fetch to complete and trigger provider rebuild
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // Verify App Bar Title
    expect(find.text('Notifications'), findsOneWidget);

    // Verify Inbox Summary Header
    expect(find.text('Notifications Inbox'), findsOneWidget);

    // Verify Date Grouping Headers
    expect(find.text('TODAY'), findsOneWidget);

    // Verify Notification titles
    expect(find.text('Leave Request Approved'), findsOneWidget);
    expect(find.text('August Payslip Disbursed'), findsOneWidget);

    // Verify Mark all read button exists when unread count > 0
    expect(find.text('Mark all read'), findsOneWidget);
  });

  testWidgets('Tapping Mark all read clears unread state', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: NotificationsScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // Tap 'Mark all read'
    final markAllButton = find.text('Mark all read');
    await tester.tap(markAllButton);
    await tester.pumpAndSettle();

    // Verify 'Mark all read' button is hidden since unread count is 0
    expect(find.text('Mark all read'), findsNothing);
  });
}
