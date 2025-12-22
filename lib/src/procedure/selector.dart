// ignore_for_file: avoid_print
import 'package:intl/intl.dart';

import 'utils.dart';

/// Schedule selection algorithms and conflict detection utilities.
///
/// This module provides the core algorithms for intelligent subject selection,
/// including weighted random selection, conflict validation, and constraint
/// checking for academic schedule generation.

/// Diagnostic function to check and report schedule conflicts.
///
/// Analyzes a complete schedule to identify and report:
/// - Duplicate subjects (same subject with different teachers)
/// - Time conflicts (overlapping schedules)
///
/// This function is primarily used for debugging and validation during
/// development and testing phases.
///
/// ## Parameters
/// - `schedule`: List of selected subjects to analyze
///
/// ## Output
/// Prints conflict reports to console for debugging purposes.
///
/// ## Example
/// ```dart
/// var schedule = [
///   [1, "Math", "Prof. A", 2, "9:00", "11:00"],
///   [1, "Math", "Prof. B", 2, "10:00", "12:00"]
/// ];

List<List<dynamic>> weightedRandomSelection(
  List<List<dynamic>> careerSchedule, // all available subjects
  int numSelectedSubjects, // number of subjects to select
  List<int> weights, // weights for each subject, related to them by index
  List<dynamic> subjectsSelected, // preselected subjects
  List<int> semesters, // semesters to consider for each student
  List<dynamic> subjectsBanned, // banned subjects
  List<List<dynamic>>
      fixedClasses, // fixed classes that must be included first of all
) {
  List<List<dynamic>> classes = fixedClasses;
  // Using a Set for faster "contains" checks.
  Set<dynamic> bannsContainer = {}; // To track already considered subjects.
  const int maxAttempts = 1000; // Limit to prevent infinite loops.

  // Process preselected classes first.
  for (var subject in subjectsSelected) {
    int attempts = 0;
    // Reset found flag for each preselected subject.
    bool found = false;
    // Loop until we find a valid candidate for the preselected subject.
    while (!found && attempts < maxAttempts) {
      attempts++;
      int index = maxWeightSubject(weights, careerSchedule, subject[1]);
      List<dynamic> candidate = careerSchedule[index];
      // Check if candidate is valid and not already banned or is not selectable
      if (checkSubject(classes, candidate, semesters) &&
          !bannsContainer.contains(candidate)) {
        classes.add(candidate);
        bannsContainer.add(candidate);
        found = true;
        weights[index] = -1;
        // Mark this every candidate as checked
      } else {
        bannsContainer.add(candidate);
        weights[index] = -1;
      }
    }
    if (!found) {
      print(
          "Warning: Unable to select a valid preselected subject for ${subject[1]} after many attempts.");
      // Generally, this should not happen if the input data is correct.
      // And we just continue to the next preselected subject.
    }
  }

  // Reset attempts for the random selection loop.
  // So starts the main selection loop.
  int attempts = 0;
  while (classes.length < numSelectedSubjects && attempts < maxAttempts) {
    attempts++;
    int index = randomWeightedSelection(weights);

    if (index == -1) {
      return classes; // No more valid candidates available.
    }
    var subject = careerSchedule[index];

    if (checkIfBanned(subjectsBanned, subject)) {
      weights[index] = -1; // Mark as checked
      continue; // Skip to the next iteration if banned
    }

    bool isBanned = false;
    for (var bannedSubject in bannsContainer) {
      if (bannedSubject[1] == subject[1]) {
        isBanned = true;
        break;
      }
    }
    if (isBanned) {
      weights[index] = -1; // Mark as checked
      continue; // Skip to the next iteration if banned
    }

    if (checkSubject(classes, subject, semesters) &&
        !bannsContainer.contains(subject)) {
      classes.add(subject);
    }
    bannsContainer.add(subject);
    weights[index] = -1;
  }

  // Optionally, if attempts reached maxAttempts and size wasn't reached,
  // you could either return what you've got or throw an error.
  //
  //
  if (classes.length < numSelectedSubjects) {
    print(
        "Warning: Could only select ${classes.length} classes out of $numSelectedSubjects.");
  }
  // Also this should not happen with correct input data.
  // And as larger is the schedule pool, less likely it is to happen.

  return classes;
}

//Check overlapping, redundance and semester range constraints
bool checkSubject(
    List<List<dynamic>> classes, List<dynamic> candidate, List<int> semesters) {
  //Checking semester constraint, store in the first position of the subject
  if (!semesters.contains(candidate[0])) {
    return false;
  }
  for (var subjectVar in classes) {
    //Checking if the subject name is the same (redundance)
    if (candidate[1] == subjectVar[1] ||
        //Checking overlapping schedules
        overlappingCheck(candidate, subjectVar)) {
      return false;
    }
  }
  return true;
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

// Joins all the constrainst previously defined
// to check if a group of classes is valid
bool classesCheck(List<List<dynamic>> classes, List<int> semesters,
    List<dynamic> subjectsSelected, List<dynamic> subjectsBanned) {
  // 1. Check semesters
  for (var classItem in classes) {
    if (!semesters.contains(classItem[0])) {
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
      if (classes[i][1] == classes[j][1] ||
          overlappingCheck(classes[i], classes[j])) {
        return false;
      }
    }
  }

  return true;
}
