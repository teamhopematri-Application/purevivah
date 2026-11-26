import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('App launches with registration screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TrueNikaahApp());

    // Verify that the registration screen is displayed
    expect(find.text('Registration'), findsOneWidget);
    expect(find.text('Step 1 of 5'), findsOneWidget);
    
    // Verify that the app title is displayed
    expect(find.text('TrueNikaah'), findsNothing); // Since it's not on registration screen
  });

  testWidgets('Registration screen has progress indicator', (WidgetTester tester) async {
    await tester.pumpWidget(const TrueNikaahApp());

    // Verify progress indicator exists
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('Registration screen has navigation buttons', (WidgetTester tester) async {
    await tester.pumpWidget(const TrueNikaahApp());

    // Initially, only "Next" button should be visible
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Back'), findsNothing);
  });

  testWidgets('Step 1 shows all required fields', (WidgetTester tester) async {
    await tester.pumpWidget(const TrueNikaahApp());

    // Verify key fields exist on step 1
    expect(find.text('Contact Verification'), findsOneWidget);
    expect(find.text('Basic Details'), findsOneWidget);
    expect(find.text('Location Details'), findsOneWidget);
    expect(find.text('Security'), findsOneWidget);
  });
}