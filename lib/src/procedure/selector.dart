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
/// checkMethods(schedule); // Prints overlap and duplicate warnings
/// ```
void checkMethods(List<List<dynamic>> schedule) {
  for (var subject1 in schedule) {
    for (var subject2 in schedule) {
      // Skip if the subjects are the same
      if (subject1 == subject2) {
        continue;
      }

      // Check if it's the same subject
      if (sameSubjectCheck(subject1, subject2)) {
        print(
            "La materia ${subject1[1]} la imparten:\n${subject1[2]}\n${subject2[2]}\n");
      }

      // Check if the subjects overlap
      if (overlappingCheck(subject1, subject2)) {
        print(
            "La materia: ${subject1[1]} con ${subject1[2]} se traslapa con\nla materia ${subject2[1]} con ${subject2[2]}\n");
      }
    }
  }
}

List<List<dynamic>> weightedRandomSelection(
  List<List<dynamic>> careerSchedule,
  int numSelectedSubjects,
  List<int> weights,
  List<dynamic> subjectsSelected,
  List<int> semesters,
  List<dynamic> subjectsBanned,
) {
  List<List<dynamic>> classes = [];
  // Using a Set for faster "contains" checks.
  Set<dynamic> bannsContainer = {};
  const int maxAttempts = 1000; // Limit to prevent infinite loops.

  // Process preselected classes first.
  for (var subject in subjectsSelected) {
    int attempts = 0;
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
    // If no valid candidate was found, consider how to handle it:
    if (!found) {
      print(
          "Warning: Unable to select a valid preselected subject for ${subject[1]} after many attempts.");
      // Optionally, you can decide to break out or continue.
      //
      //
    }
  }

  // Reset attempts for the random selection loop.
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

  return classes;
}
