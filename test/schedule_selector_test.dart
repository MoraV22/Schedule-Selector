import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:schedule_selector/schedule_selector.dart';

void main() {
  const careerScheduleData = [
    [1, "Programacion I", "Pedro Pascal", 3, "9:00", "11:00", 4, "9:00", "11:00"],
    [2, "Programacion II", "Anna Taylor", 5, "10:00", "12:00", 2, "10:00", "12:00"],
    [3, "Programacion III", "John Doe", 2, "11:00", "13:00", 6, "11:00", "13:00"],
    [4, "Programacion IV", "Emily Clark", 7, "12:00", "14:00", 1, "12:00", "14:00"],
    [5, "Matematicas I", "Sarah Connor", 4, "8:00", "10:00", 5, "8:00", "10:00"],
    [6, "Fisica I", "James Smith", 6, "13:00", "15:00", 3, "13:00", "15:00"],
    [7, "Quimica I", "Laura Johnson", 1, "14:00", "16:00", 2, "14:00", "16:00"],
    [8, "Historia", "Michael Brown", 3, "15:00", "17:00", 6, "15:00", "17:00"],
    [9, "Ingles", "Sophia Davis", 5, "16:00", "18:00", 4, "16:00", "18:00"],
    [10, "Arte", "William Wilson", 2, "17:00", "19:00", 1, "17:00", "19:00"]
  ];

  testWidgets('enter the period', (WidgetTester tester) async {
    // Build the FiltersView widget.
    await tester.pumpWidget(const MaterialApp(
      home: FiltersView(careerSchedule: careerScheduleData),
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
    expect(find.text("2025A"), findsOneWidget); // Replace "Option 1" with the actual first option text.
  });
}
