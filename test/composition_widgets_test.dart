import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_app/core/widgets/app_page_section.dart';
import 'package:hrms_app/core/widgets/app_primary_action.dart';
import 'package:hrms_app/core/widgets/app_summary_header.dart';

void main() {
  group('Composition Helper Widgets Tests', () {
    testWidgets('AppPageSection renders section header and child content', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppPageSection(
              title: 'Recent Activity',
              actionTitle: 'View All',
              child: Text('Section Child'),
            ),
          ),
        ),
      );

      expect(find.text('Recent Activity'), findsOneWidget);
      expect(find.text('View All'), findsOneWidget);
      expect(find.text('Section Child'), findsOneWidget);
    });

    testWidgets('AppPrimaryAction renders inline and handles tap', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppPrimaryAction(
              label: 'Clock Out',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Clock Out'), findsOneWidget);
      await tester.tap(find.text('Clock Out'));
      expect(tapped, isTrue);
    });

    testWidgets('AppSummaryHeader renders title and subtitle', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppSummaryHeader(
              title: 'Team Attendance',
              subtitle: '18 active members checked in today',
            ),
          ),
        ),
      );

      expect(find.text('Team Attendance'), findsOneWidget);
      expect(find.text('18 active members checked in today'), findsOneWidget);
    });
  });
}
