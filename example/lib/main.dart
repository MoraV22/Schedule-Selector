import 'package:flutter/material.dart';
import 'package:schedule_selector/schedule_selector.dart';

void main() {
  runApp(const MyApp());
}

//In order to implement you'll need to pass a list of lists with the following structure:
//The firts element id the semester of the subject [int]
//The second element is the name of the subject [String]
//The third element is the name of the teacher [String]
// and the rest od the elements are the schedule of the subject
// day from 1 to 6 and range of hours in [HH:mm] format
const careerScheduleData = [
  [1, "Programacion I", "Pedro Pascal", 3, "9:00", "11:00", 4, "9:00", "11:00"],
  [1, "Programacion I", "Jane Doe", 3, "9:00", "11:00", 4, "9:00", "11:00"],
  [1, "Programacion I", "Alice Smith", 3, "9:00", "11:00", 4, "9:00", "11:00"],
  [
    2,
    "Programacion II",
    "Bob Johnson",
    5,
    "10:00",
    "12:00",
    2,
    "10:00",
    "12:00"
  ],
  [
    2,
    "Programacion II",
    "Anna Taylor",
    5,
    "10:00",
    "12:00",
    2,
    "10:00",
    "12:00"
  ],
  [3, "Programacion III", "John Doe", 2, "11:00", "13:00", 6, "11:00", "13:00"],
  [
    4,
    "Programacion IV",
    "Emily Clark",
    5,
    "12:00",
    "14:00",
    1,
    "12:00",
    "14:00"
  ],
  [5, "Matematicas I", "Sarah Connor", 4, "8:00", "10:00", 5, "8:00", "10:00"],
  [6, "Fisica I", "James Smith", 6, "13:00", "15:00", 3, "13:00", "15:00"],
  [7, "Quimica I", "Laura Johnson", 1, "14:00", "16:00", 2, "14:00", "16:00"],
  [8, "Historia", "Michael Brown", 3, "15:00", "17:00", 6, "15:00", "17:00"],
  [9, "Ingles", "Sophia Davis", 5, "16:00", "18:00", 4, "16:00", "18:00"],
  [10, "Arte", "William Wilson", 2, "17:00", "19:00", 1, "17:00", "19:00"]
];

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SimplePage(),
      routes: {
        "/filters": (context) =>
            const FiltersView(careerSchedule: careerScheduleData),
        "/calendar": (context) => const Calendar(),
      },
    );
  }
}

class SimplePage extends StatelessWidget {
  const SimplePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: FiltersView(careerSchedule: careerScheduleData),
    );
  }
}
//Improve calendar view
//Refactor filters view
//Standardize var names and datatypes
//Redirect to filters view after every reload of the calendar
//Export some schedule configurations PDF
//Dark mode support
//Keyboard navigation support
//Create tests 
//Implement api data
