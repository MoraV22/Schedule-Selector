// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horario/main.dart';


void main() {
  group('App Navigation and Filters Tests', () {
    testWidgets('Verify FiltersView is displayed initially', (WidgetTester tester) async {
      // Build the app and trigger a frame.
      await tester.pumpWidget(const MyApp());

      // Verify FiltersView is displayed.
      expect(find.text('Filtros'), findsOneWidget);
    });

    testWidgets('Verify snackbar when navigating without confirming filters', (WidgetTester tester) async {
      // Build the app and trigger a frame.
      await tester.pumpWidget(const MyApp());

      // Tap the calendar icon without confirming filters.
      await tester.tap(find.byIcon(Icons.calendar_today));
      await tester.pump();

      // Verify snackbar is shown.
      expect(find.text('Por favor, confirma tus filtros antes de continuar'), findsOneWidget);
    });

    testWidgets('Verify validation error when confirming filters without selecting a period', (WidgetTester tester) async {
      // Build the app and trigger a frame.
      await tester.pumpWidget(const MyApp());

      // Try to confirm filters without selecting a period.
      await tester.tap(find.text('Confirmar'));
      await tester.pump();

      // Verify validation error.
      expect(find.text('Por favor, selecciona tu periodo de ingreso'), findsOneWidget);
    });

  });
}
