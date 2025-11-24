import 'package:intl/intl.dart';
import 'dart:math';
import 'package:excel/excel.dart';
import 'dart:typed_data';

/// Utility functions for schedule processing, validation, and time management.
///
/// This module provides essential utility functions used throughout the
/// schedule selector system for:
/// - Time conflict detection
/// - Subject validation
/// - Schedule constraint checking
/// - Time format conversions
/// - Calendar calculations

/// Checks if two subjects are the same subject (same name).
///
/// This function compares the subject names (index 1) of two subject entries
/// to determine if they represent the same course offered by different teachers
/// or at different times.
///
/// ## Parameters
/// - `subject1`: First subject to compare [semester, name, teacher, ...]
/// - `subject2`: Second subject to compare [semester, name, teacher, ...]
///
/// ## Returns
/// `true` if both subjects have the same name, `false` otherwise.
///
/// ## Example
/// ```dart
/// var math1 = [1, "Mathematics", "Prof. Smith", 2, "9:00", "11:00"];
/// var math2 = [1, "Mathematics", "Prof. Johnson", 4, "14:00", "16:00"];
/// print(sameSubjectCheck(math1, math2)); // true
/// ```
bool sameSubjectCheck(List<dynamic> subject1, List<dynamic> subject2) {
  return subject1[1] == subject2[1];
}

/// Checks if two time intervals overlap.
///
/// Determines whether two time periods have any overlapping minutes.
/// This is used to detect scheduling conflicts between subjects.
///
/// ## Parameters
/// - `start1`: Start time of first interval
/// - `end1`: End time of first interval
/// - `start2`: Start time of second interval
/// - `end2`: End time of second interval
///
/// ## Returns
/// `true` if the time intervals overlap, `false` otherwise.
///
/// ## Example
/// ```dart
/// var start1 = DateTime.parse("2024-01-01 09:00:00");
/// var end1 = DateTime.parse("2024-01-01 11:00:00");
/// var start2 = DateTime.parse("2024-01-01 10:00:00");
/// var end2 = DateTime.parse("2024-01-01 12:00:00");
/// print(timeOverlap(start1, end1, start2, end2)); // true
/// ```
bool timeOverlap(
    DateTime start1, DateTime end1, DateTime start2, DateTime end2) {
  return (start1.isBefore(end2) && end1.isAfter(start2));
}

/// Checks if two subjects have overlapping schedules on any shared days.
///
/// This function performs comprehensive conflict detection by:
/// 1. Identifying days when both subjects are scheduled
/// 2. Checking for time overlaps on those shared days
/// 3. Accounting for subjects with multiple weekly sessions
///
/// ## Parameters
/// - `subject1`: First subject with schedule [semester, name, teacher, day1, start1, end1, ...]
/// - `subject2`: Second subject with schedule [semester, name, teacher, day1, start1, end1, ...]
///
/// ## Returns
/// `true` if subjects overlap on any day, `false` otherwise.
///
/// ## Schedule Format
/// Each subject can have multiple time slots at indices [3,6,9] for days
/// and [4,5], [7,8], [10,11] for start/end times respectively.
///
/// ## Example
/// ```dart
/// var prog1 = [1, "Programming", "Smith", 2, "9:00", "11:00", 4, "9:00", "11:00"];
/// var math1 = [1, "Mathematics", "Johnson", 2, "10:00", "12:00"];
/// print(overlappingCheck(prog1, math1)); // true (overlaps on day 2)
/// ```
bool overlappingCheck(List subject1, List subject2) {
  // Initialize a list for matched days
  List<int> indexfOfDays = [3, 6, 9];
  DateFormat format = DateFormat('HH:mm');

  Map<int, int> coincidences = {};
  for (int d1 in indexfOfDays) {
    for (int d2 in indexfOfDays) {
      if (subject1.length >= d1 + 1 && subject2.length >= d2 + 1) {
        if (subject1[d1] == subject2[d2]) {
          coincidences[d1] = d2;
        }
      }
    }
  }

  for (var coincidence in coincidences.entries) {
    //if it does, then we can check the time
    DateTime start1 = format.parse(subject1[coincidence.key + 1]);
    DateTime end1 = format.parse(subject1[coincidence.key + 2]);
    DateTime start2 = format.parse(subject2[coincidence.value + 1]);
    DateTime end2 = format.parse(subject2[coincidence.value + 2]);
    if (timeOverlap(start1, end1, start2, end2)) {
      return true;
    }
  }
  return false;
}

/// Validates if a subject belongs to allowed semesters.
///
/// This function checks whether a subject's semester is within the list of
/// semesters that the student can take based on their entry period and
/// academic progress.
///
/// ## Parameters
/// - `semesters`: List of allowed semester numbers (e.g., [1, 2, 3, 4])
/// - `subject`: Subject array where index 0 contains the semester number
///
/// ## Returns
/// `true` if the subject's semester is in the allowed list, `false` otherwise.
///
/// ## Example
/// ```dart
/// var allowedSemesters = [1, 2, 3];
/// var subject = [2, "Mathematics", "Prof. Smith", 2, "9:00", "11:00"];
/// print(semesterCheck(allowedSemesters, subject)); // true
/// ```
bool semesterCheck(List<int> semesters, List subject) {
  // Check if the subject's semester is in the list of semesters
  if (semesters.contains(subject[0])) {
    return true;
  }
  return false;
}

/// Formats time strings to ensure consistent HH:mm format.
///
/// Converts time strings that may have single-digit minutes to double-digit
/// format for consistent parsing and display.
///
/// ## Parameters
/// - `time`: Time string that may be in H:m or HH:mm format
///
/// ## Returns
/// Properly formatted time string in HH:mm format.
///
/// ## Example
/// ```dart
/// print(stringDateTimeFormat("9:5")); // "9:50"
/// print(stringDateTimeFormat("14:30")); // "14:30"
/// ```
String stringDateTimeFormat(String time) {
  // Check if the time string ends with ":0" and add a "0" if necessary
  if (RegExp(r"^\d{1,2}:\d{1}$").hasMatch(time)) {
    return "${time}0";
  }
  return time;
}

/// Converts a decimal time value to HH:mm string format.
///
/// Transforms decimal hour representations (e.g., 9.5 for 9:30) into
/// standard time format strings used throughout the application.
///
/// ## Parameters
/// - `time`: Decimal time where .0 = :00 and .5 = :30
///
/// ## Returns
/// Time string in HH:mm format.
///
/// ## Example
/// ```dart
/// print(fromDoubleToStringTime(9.0)); // "9:00"
/// print(fromDoubleToStringTime(14.5)); // "14:30"
/// ```
String fromDoubleToStringTime(double time) {
  // Check if the time is a whole number
  if (time % 1 == 0) {
    return "${time.toInt()}:00";
  } else {
    return "${time.toInt()}:30";
  }
}

// from the horas list, get the index of the input time
int indexOfTime(String time) {
  final List<String> horas = List.generate(30, (index) {
    int hour = 7 + (index ~/ 2);
    String minute = (index % 2 == 0) ? '00' : '30';
    return '$hour:$minute';
  });
  return horas.indexOf(time);
}

//Check overlapping, redundance and semester range constraints
bool checkSubject(
    List<List<dynamic>> classes, List<dynamic> candidate, List<int> semesters) {
  if (!semesterCheck(semesters, candidate)) {
    return false;
  }
  for (var subjectVar in classes) {
    if (sameSubjectCheck(candidate, subjectVar) ||
        overlappingCheck(candidate, subjectVar)) {
      return false;
    }
  }
  return true;
}

//Get the max weight from subjects named 'name'
int maxWeightSubject(
    List<int> weights, List<List<dynamic>> careerSchedule, String name) {
  int max = 0, index = 0;
  for (int i = 0; i < careerSchedule.length; i++) {
    if (careerSchedule[i][1] == name) {
      if (weights[i] > max) {
        max = weights[i];
        index = i;
      }
    }
  }
  return index;
}

//Select a random subject from the list of subjects
//taking into account the weights
int randomWeightedSelection(List<int> weights) {
  Random rand = Random();
  int totalWeight =
      weights.fold(0, (sum, weight) => sum + weight); // Calculate total weight

  if (totalWeight <= 0) {
    if (weights.any((element) => element > 0)) {
      return weights.indexWhere((weight) =>
          weight > 0); // Return the index of the first positive weight
    } else {
      return -1; // Return -1 if there are no weights
    }
  }

  int randomValue = rand
      .nextInt(totalWeight); // Generate a random value within the total weight
  int runningTotal = 0;

  for (int i = 0; i < weights.length; i++) {
    runningTotal += weights[i];
    if (randomValue < runningTotal) {
      return i; // Return the index of the selected subject
    }
  }

  // Fallback: If no selection is made, return the index of the maximum weight
  return weights.indexWhere(
      (weight) => weight == weights.reduce((a, b) => a > b ? a : b));
}

//according to the period, get the semesters
//that are accessible
List<int> semesterRange(String period) {
  List<String> periods = List.generate(
    30, // Generate items from 2025A to 2010B
    (index) {
      int year = 2025 - ((index) ~/ 2);
      String semester = (index % 2 == 0) ? "B" : "A";
      return '$year$semester'; // Return the formatted string
    },
  );
  int startIndex = periods.indexOf(period);
  int semestersPassed = startIndex + 3; // Adjust for reverse order
  List<int> semesters = [];
  for (int i = 1; i <= semestersPassed; i++) {
    if (i > 10) {
      break;
    }
    semesters.add(i);
  }
  return semesters;
}

//From the time string, get the index
//according a calendar 7am to 9pm
int timeToIndex(String time) {
  List<String> parts = time.split(':');
  int hour = int.parse(parts[0]);
  int minute = int.parse(parts[1]);

  // Assuming the schedule starts at 7:00 AM and each interval is 30 minutes
  int startHour = 7;
  int index = (hour - startHour) * 2 + (minute ~/ 30);
  return index;
}

DateTime fromStringToDateTime(String time) {
  DateFormat format = DateFormat('HH:mm');
  return format.parse(time);
}

//Set the class in the events list
//in a specific column
void setClass(int column, List<List<String?>> events, String start, String end,
    String subjectName) {
  int startIndex = timeToIndex(start);
  int endIndex = timeToIndex(end);
  for (int i = startIndex; i < endIndex; i++) {
    events[column][i] = subjectName;
  }
}

bool findListfromLIST(List<dynamic> list, List<dynamic> item) {
  for (int i = 0; i < list.length; i++) {
    if (list[i].length >= item.length &&
        list[i].sublist(0, item.length).toString() == item.toString()) {
      return true;
    }
  }
  return false;
}

void removeListFromList(List<dynamic> list, List<dynamic> item) {
  list.removeWhere((element) =>
      element.length == item.length &&
      element.asMap().entries.every((entry) => entry.value == item[entry.key]));
}

/// Checks if a candidate subject is in the list of banned subjects.
/// All of this from FiltersView logic
bool checkIfBanned(List<dynamic> preBannedSubjects, List<dynamic> candidate) {
  for (var banned in preBannedSubjects) {
    if (banned[1] == candidate[1]) {
      return true; // The candidate is banned
    }
  }
  return false; // The candidate is not banned
}

String formatTime(double value) {
  int hour = value.floor();
  int minute = ((value - hour) * 60).round();
  return '$hour:${minute.toString().padLeft(2, '0')}';
}

/// Assigns unique integer labels to each distinct color in the schedule cells.
/// This to set colors to subjects in the schedule
Map<String, int> getColorLabels(List<List<String?>> cells) {
  Map<String, int> colorLabels = {};
  int label = 1;
  for (var row in cells) {
    for (var cell in row) {
      if (cell != null) {
        if (!colorLabels.containsKey(cell)) {
          colorLabels[cell] = label; // Assign a new label
          label++;
        }
      }
    }
  }
  return colorLabels;
}

// Set colors according to the index of the subject
// As the max number of colors is 12, there are only aviable 12 colors
int getColor(int n) {
  const colors = [
    0xFFFF0000, // Red
    0xFF0000FF, // Blue
    0xFF00FF00, // Green
    0xFFFFA500, // Orange
    0xFF800080, // Purple
    0xFFFFFF00, // Yellow
    0xFF00FFFF, // Cyan
    0xFFFF69B4, // Pink
    0xFF008080, // Teal
    0xFF4B0082, // Indigo
    0xFFFFFFFF, // White
    0xFFFFC107, // Amber
  ];

  return colors[n - 1];
}

// Froms a group selected of classes, use its data to make a usdertandable format
// for the final pdf display
List<List<dynamic>> normalizeClasses(List<List<dynamic>> classes) {
  String classesHours = "";
  List<List<dynamic>> normalizedClasses = [];
  Map<int, String> days = {
    1: "Lunes",
    2: "Martes",
    3: "Miercoles",
    4: "Jueves",
    5: "Viernes",
    6: "Sabado"
  };

  for (var classItem in classes) {
    List<dynamic> classNormalized = [];
    classNormalized.add(classItem[0]); // Semester
    classNormalized.add(classItem[1]); // Subject
    classNormalized.add(classItem[2]); // Teacher

    for (int i = 3; i < classItem.length; i += 3) {
      if (i + 2 < classItem.length) {
        String day = days[classItem[i]] ?? "Unknown";
        String start = classItem[i + 1];
        String end = classItem[i + 2];
        classesHours += "$day de $start a $end \n";
      }
    }
    classNormalized.add(classesHours);
    classesHours = "";
    normalizedClasses.add(classNormalized);
  }
  return normalizedClasses;
}

/// Calculates how many consecutive time slots a subject occupies
int calculateSubjectBlockHeight(
    int dayIndex, int startHour, String subject, List<List<String?>> cells) {
  int height = 1;
  int currentHour = startHour + 1;

  while (currentHour < cells[dayIndex].length &&
      cells[dayIndex][currentHour] == subject) {
    height++;
    currentHour++;
  }

  return height;
}

/// Checks if the current cell is part of a subject block that started in a previous hour
bool isPartOfPreviousBlock(
    int dayIndex, int hourIndex, String cell, List<List<String?>> cells) {
  if (hourIndex == 0) return false;
  return cells[dayIndex][hourIndex - 1] == cell;
}

/// Checks if the current cell is the start of a subject block (spanning multiple time slots)
bool isStartOfSubjectBlock(
    int dayIndex, int hourIndex, String cell, List<List<String?>> cells) {
  // Check if previous hour has the same subject
  if (hourIndex > 0 && cells[dayIndex][hourIndex - 1] == cell) {
    return false; // This is a continuation, not the start
  }

  // Check if next hour has the same subject (making this the start of a block)
  if (hourIndex < cells[dayIndex].length - 1 &&
      cells[dayIndex][hourIndex + 1] == cell) {
    return true; // This is the start of a multi-hour block
  }

  return false; // This is a single-hour subject
}

// Joins all the constrainst previously defined
// to check if a group of classes is valid
bool classesCheck(List<List<dynamic>> classes, List<int> semesters,
    List<dynamic> subjectsSelected, List<dynamic> subjectsBanned) {
  // 1. Check semesters
  for (var classItem in classes) {
    if (!semesterCheck(semesters, classItem)) {
      return false;
    }
  }

  // 2. Check that all selected and deselected subjects are present
  final selectedNames = subjectsSelected.map((s) => s[1]).toSet();
  final bannedNames = subjectsBanned.map((s) => s[1]).toSet();
  final classNames = classes.map((c) => c[1]).toSet();
  if (classNames.containsAll(selectedNames) ||
      classNames.intersection(bannedNames).isNotEmpty) {
    return false;
  }

  // 3. Check for overlaps and duplicate subjects (compare each pair once)
  for (int i = 0; i < classes.length; i++) {
    for (int j = i + 1; j < classes.length; j++) {
      if (sameSubjectCheck(classes[i], classes[j]) ||
          overlappingCheck(classes[i], classes[j])) {
        return false;
      }
    }
  }

  return true;
}

List<List<dynamic>> fromArrayToList(
    List<bool> classesSelection, List<List<dynamic>> careerSchedule) {
  List<List<dynamic>> classes = [];
  for (int i = 0; i < classesSelection.length; i++) {
    if (classesSelection[i]) {
      classes.add(careerSchedule[i]);
    }
  }
  return classes;
}

// Developer utility to calculate fitness score
// according to the weights of the selected subjects
int fitness(List<List<dynamic>> classes, List<int> weights,
    List<List<dynamic>> careerSchedule) {
  int score = 0;
  for (var classItem in classes) {
    // Calculate the score based on the weights of the selected subjects
    int index = careerSchedule.indexOf(classItem);
    score += weights[index];
    // You can add more complex scoring logic here based on classItem properties
  }
  return score;
}

// Function to first of all, fill the final schedule with the preselcted subjects
// also using random weighted selection logic
List<List<dynamic>> fillSubjectsSelected(
    List<dynamic> subjectsSelected,
    List<List<dynamic>> careerSchedule,
    List<int> weights,
    List<int> semesters) {
  List<List<dynamic>> subjectsSelectedArray = [];
  for (int i = 0; i < subjectsSelected.length; i++) {
    var subject = subjectsSelected[i];
    int index = maxWeightSubject(weights, careerSchedule, subject[1]);
    if (checkSubject(subjectsSelectedArray, careerSchedule[index], semesters)) {
      subjectsSelectedArray.add(careerSchedule[index]);
    } else {
      i--;
    }
    weights[index] = -1; // Mark as checked
  }
  return subjectsSelectedArray;
}

// For tutor view, read the excel file with students data
Map<List<String>, int> readExcel(Uint8List bytes) {
  var excel = Excel.decodeBytes(bytes);
  Map<List<String>, int> studentActivities = {};
  // Get the first sheet (by name)
  var sheet = excel.tables[excel.tables.keys.first];
  if (sheet == null) return {};
  List<String> studentData = [];
  for (var row in sheet.rows.skip(1)) {
    studentData = [
      row[0]?.value.toString() ?? '',
      row[1]?.value.toString() ?? ''
    ];
    studentActivities[studentData] = row[13]!.value ?? 0;
  }
  return studentActivities;
}

// Function to match the semesters list to a boolean list
// got from the semesters student selection
List<bool> checkSemesters(List<int> semesters) {
  List<bool> semestersBool = List.filled(10, false);
  for (int semester in semesters) {
    semestersBool[semester - 1] = true;
  }
  return semestersBool;
}
