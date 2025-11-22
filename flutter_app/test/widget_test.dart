// Widget test for Seizure Detection SOS App

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('App launches with connect screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SeizureDetectionApp());

    // Verify that we start at the connect screen
    expect(find.text('Seizure Detection'), findsOneWidget);
    expect(find.text('SOS Emergency System'), findsOneWidget);
    expect(find.text('Connect to Raspberry Pi'), findsOneWidget);

    // Verify the connect button exists
    expect(find.text('Connect'), findsOneWidget);
  });

  testWidgets('IP input field exists', (WidgetTester tester) async {
    await tester.pumpWidget(const SeizureDetectionApp());

    // Find the IP address input field
    expect(find.byType(TextField), findsAtLeastNWidgets(1));
  });
}
