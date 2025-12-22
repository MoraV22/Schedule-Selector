import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:schedule_selector/schedule_selector.dart';

void main() {
  testWidgets('enter the period', (WidgetTester tester) async {
    // Build the FiltersView widget.
    await tester.pumpWidget(const MaterialApp(
      home: FiltersView(
        careerSchedule: [],
      ),
    ));

    // Verify that the widget is displayed.
    expect(find.byType(FiltersView), findsOneWidget);

    // Tap on the dropdown to open it.
    await tester.tap(find.text("Selecciona tu periodo de ingreso"));
    await tester.pumpAndSettle();

    // Select the first option from the dropdown.
    final firstOption = find.text("2025A").first;
    await tester.tap(firstOption);
    await tester.pumpAndSettle();

    // Verify the first option is selected.
    expect(find.text("2025A"),
        findsOneWidget); // Replace "Option 1" with the actual first option text.
  });
}
