import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import 'package:hrms_app/features/learning/presentation/screens/learning_screen.dart';

void main() {
  testWidgets('LearningScreen renders summary cards, courses, and certifications', (WidgetTester tester) async {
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

    // Verify AppBar and Summary Title
    expect(find.text('Learning & Development'), findsOneWidget);
    expect(find.text('My Learning & Upskilling'), findsOneWidget);

    // Verify In Progress Course
    expect(find.text('Information Security & POSH Compliance 2026'), findsOneWidget);

    // Verify Completed Course
    expect(find.text('Advanced Flutter State Management with Riverpod 2.0'), findsOneWidget);

    // Verify Certifications Section
    expect(find.text('My Certifications'), findsOneWidget);
    expect(find.text('AWS Certified Solutions Architect – Associate'), findsOneWidget);
  });
}
