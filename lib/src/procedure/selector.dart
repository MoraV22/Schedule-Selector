// ignore_for_file: avoid_print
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
