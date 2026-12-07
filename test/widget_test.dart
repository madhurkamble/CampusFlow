import 'package:campus_flow/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CampusFlow starter screen renders title and notice', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CampusFlowApp());

    expect(find.text('CampusFlow'), findsAtLeastNWidgets(1));
    expect(
      find.text('Smart College Operations & Complaint Management Platform'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.apartment_rounded), findsOneWidget);
  });
}
