import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_chip.dart';
import 'package:hrms_app/core/widgets/app_list_tile.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';

void main() {
  group('Core Component System Tests', () {
    testWidgets('AppCard renders child and responds to onTap', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppCard(
              variant: AppCardVariant.interactive,
              onTap: () => tapped = true,
              child: const Text('Card Content'),
            ),
          ),
        ),
      );

      expect(find.text('Card Content'), findsOneWidget);
      await tester.tap(find.text('Card Content'));
      expect(tapped, isTrue);
    });

    testWidgets('AppButton primary CTA renders label and handles tap', (tester) async {
      bool pressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(
              text: 'Submit Request',
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Submit Request'), findsOneWidget);
      await tester.tap(find.text('Submit Request'));
      expect(pressed, isTrue);
    });

    testWidgets('AppButton displays loading indicator when isLoading is true', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppButton(
              text: 'Loading Action',
              isLoading: true,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('AppChip renders selected state properly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppChip(
              label: 'Active Filter',
              isSelected: true,
            ),
          ),
        ),
      );

      expect(find.text('Active Filter'), findsOneWidget);
    });

    testWidgets('AppListTile renders leading, title, subtitle, and trailing', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppListTile(
              leading: Icon(Icons.person_rounded),
              title: 'Employee Name',
              subtitle: 'Software Engineer',
              trailing: AppStatusBadge(
                statusText: 'Active',
                bgColor: Colors.green,
                textColor: Colors.white,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Employee Name'), findsOneWidget);
      expect(find.text('Software Engineer'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
    });
  });
}
