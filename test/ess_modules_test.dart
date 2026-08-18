import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/performance/presentation/screens/performance_screen.dart';
import 'package:hrms_app/features/learning/presentation/screens/learning_screen.dart';
import 'package:hrms_app/features/communication/presentation/screens/communication_screen.dart';

void main() {
  testWidgets('PerformanceScreen renders active review cycle and goals list', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: PerformanceScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Performance & Goals'), findsOneWidget);
    expect(find.text('H1 2026 Annual Performance Review'), findsOneWidget);
    expect(find.textContaining('My Goals'), findsOneWidget);
    expect(find.text('Migrate Core Mobile ESS Architecture'), findsOneWidget);
  });

  testWidgets('LearningScreen renders assigned courses and status chips', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localStorageService = LocalStorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
        ],
        child: const MaterialApp(
          home: LearningScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Learning & Development'), findsOneWidget);
    expect(find.text('In Progress Courses'), findsOneWidget);
    expect(find.text('Information Security & POSH Compliance 2026'), findsOneWidget);
    expect(find.text('Advanced Flutter State Management with Riverpod 2.0'), findsOneWidget);
  });

  testWidgets('CommunicationScreen renders official feed items and category filters', (WidgetTester tester) async {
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

    expect(find.text('Official Communications'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Policy').first, findsOneWidget);
    expect(find.text('Updated Hybrid Work & Remote Allowance Policy 2026'), findsWidgets);
  });
}
