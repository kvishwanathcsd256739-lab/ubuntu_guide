// This is a basic Flutter widget test for the Ubuntu Smart Tutor app.
// It verifies that the application builds, loads the splash screen,
// initializes state, and navigates to the dashboard successfully.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ubuntu_gude/main.dart';

void main() {
  testWidgets('App shell and dashboard loading smoke test', (WidgetTester tester) async {
    // Set mock values for SharedPreferences before loading widgets
    SharedPreferences.setMockInitialValues({});

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the splash / loading screen is displayed initially
    expect(find.byIcon(Icons.terminal), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for the simulated async initialization to complete
    await tester.pumpAndSettle();

    // Verify that we are navigated to the NavigationShell & HomeScreen
    // Check for the welcome header text on the HomeScreen
    expect(find.textContaining('Welcome back'), findsOneWidget);
    expect(find.text('Current Streak'), findsOneWidget);
    expect(find.text('Earned Points'), findsOneWidget);
  });
}
