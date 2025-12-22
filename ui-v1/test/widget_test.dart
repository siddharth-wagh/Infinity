// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:advisor_360/main.dart';

void main() {
  group('Advisor-360 App Tests', () {
    testWidgets('App should start without crashing', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const ProviderScope(child: Advisor360App()));

      // Verify that the app starts successfully
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('App should have proper theme configuration', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const ProviderScope(child: Advisor360App()));

      // Verify theme is applied
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.theme, isNotNull);
      expect(materialApp.darkTheme, isNotNull);
    });

    testWidgets('App should show loading or content states', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const ProviderScope(child: Advisor360App()));

      // Initially should show MaterialApp
      expect(find.byType(MaterialApp), findsOneWidget);
      
      // Wait for content to load
      await tester.pump(const Duration(seconds: 3));
      
      // Should show either loading indicator or content
      final hasLoadingIndicator = find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
      final hasAppBar = find.byType(AppBar).evaluate().isNotEmpty;
      
      expect(hasLoadingIndicator || hasAppBar, isTrue);
    });

    testWidgets('App should have navigation structure', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const ProviderScope(child: Advisor360App()));

      // Wait for content to load
      await tester.pump(const Duration(seconds: 3));
      
      // Should have either loading or navigation elements
      final hasLoadingIndicator = find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
      final hasFloatingActionButton = find.byType(FloatingActionButton).evaluate().isNotEmpty;
      final hasAppBar = find.byType(AppBar).evaluate().isNotEmpty;
      
      expect(hasLoadingIndicator || hasFloatingActionButton || hasAppBar, isTrue);
    });

    testWidgets('App should handle error states gracefully', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const ProviderScope(child: Advisor360App()));

      // Wait for potential error states
      await tester.pump(const Duration(seconds: 3));
      
      // Should still have MaterialApp
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('App should have proper widget structure', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const ProviderScope(child: Advisor360App()));

      // Wait for content to load
      await tester.pump(const Duration(seconds: 3));
      
      // Should have proper widget hierarchy
      expect(find.byType(ProviderScope), findsOneWidget);
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
