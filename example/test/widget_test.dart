import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('Enter period and select first dropdown option', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the dropdown is present.
    expect(find.text('Selecciona tu periodo de ingreso'), findsOneWidget);

    // Tap the dropdown to open it.
    await tester.tap(find.text('Selecciona tu periodo de ingreso'));
    await tester.pumpAndSettle(); // Wait for the dropdown to open.

    // Select the first option ('2025A') from the dropdown.
    await tester.tap(find.text('2025A').first);
    await tester.pumpAndSettle(); // Wait for the selection to complete.

    // Verify that the selected value is now displayed.
    expect(find.text('2025A'), findsOneWidget);
    expect(find.text('Confirmar'), findsOneWidget); // Check if the confirm button is present
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle(); // Wait for the confirmation to complete.
    expect(find.text("Filtros seleccionados correctamente"), findsOneWidget); // Check if the confirmation message is displayed
   expect(find.byIcon(Icons.calendar_today), findsOneWidget); // Check if the calendar icon is present
    await tester.tap(find.byIcon(Icons.calendar_today));
    await tester.pumpAndSettle(); // Wait for the navigation to complete.
    expect(find.text("Calendario"), findsOneWidget); // Check if the calendar page is displayed*/
  });
}