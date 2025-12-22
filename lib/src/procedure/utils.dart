import 'dart:math';

/// Utility functions for schedule processing, validation, and time management.
///
/// This module provides essential utility functions used throughout the
/// schedule selector system for:
/// - Time conflict detection
/// - Subject validation
/// - Schedule constraint checking
/// - Time format conversions
/// - Calendar calculations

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

// Function to match the semesters list to a boolean list
// got from the semesters student selection
List<bool> checkSemesters(List<int> semesters) {
  List<bool> semestersBool = List.filled(10, false);
  for (int semester in semesters) {
    semestersBool[semester - 1] = true;
  }
  return semestersBool;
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
