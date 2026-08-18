import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/performance/presentation/screens/performance_screen.dart';

void main() {
  testWidgets('PerformanceScreen renders active cycle, overall progress, goals, and feedback', (WidgetTester tester) async {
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

    // Settle async loading
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Verify App Bar Title
    expect(find.text('Performance & Goals'), findsOneWidget);

    // Verify Active Cycle Header
    expect(find.text('CURRENT PERFORMANCE CYCLE'), findsOneWidget);
    expect(find.text('H1 2026 Annual Performance Review'), findsOneWidget);

    // Verify Overall Goal Progress Card
    expect(find.text('Overall Goal Progress'), findsOneWidget);

    // Verify Goal Items
    expect(find.text('Migrate Core Mobile ESS Architecture'), findsOneWidget);
    expect(find.text('Implement Slate & Teal Design System Tokens'), findsOneWidget);

    // Verify Self Review Status
    expect(find.text('Self Review Status'), findsOneWidget);
    expect(find.text('Annual Self-Assessment'), findsOneWidget);

    // Verify Published Manager Feedback
    expect(find.text('Published Manager Feedback'), findsOneWidget);
  });
}
