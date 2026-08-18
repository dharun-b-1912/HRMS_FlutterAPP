import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/documents/presentation/screens/documents_screen.dart';

void main() {
  testWidgets('DocumentsScreen renders vault summary, category chips, and document list', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: DocumentsScreen(),
        ),
      ),
    );

    // Settle async loading
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Verify App Bar Title
    expect(find.text('My Documents'), findsOneWidget);

    // Verify Vault Top Summary Header
    expect(find.text('Employee Documents Vault'), findsOneWidget);

    // Verify Category Filter Chips
    expect(find.text('Employment'), findsWidgets);
    expect(find.text('Identity'), findsWidgets);
    expect(find.text('Tax'), findsWidgets);

    // Verify Document items
    expect(find.text('Employment Agreement Contract'), findsOneWidget);
    expect(find.text('Form 16 Tax Certificate FY 25-26'), findsOneWidget);
  });

  testWidgets('DocumentsScreen category filter updates list items', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: DocumentsScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Tap 'Tax' Category Chip
    final taxChip = find.text('Tax').first;
    await tester.tap(taxChip);
    await tester.pumpAndSettle();

    // Verify Tax document is displayed and Employment document is filtered out
    expect(find.text('Form 16 Tax Certificate FY 25-26'), findsOneWidget);
    expect(find.text('Employment Agreement Contract'), findsNothing);
  });
}
