// ignore_for_file: avoid_print
import 'package:intl/intl.dart';
import 'package:schedule_selector/src/procedure/utils.dart';

/// Weight calculation system for intelligent subject selection.
///
/// This module implements algorithms to calculate preference weights for each
/// subject in the career schedule, enabling intelligent selection based on:
/// - Time preferences
/// - Teacher preferences
/// - Day preferences
/// - Semester constraints
///
/// The weight system allows the schedule generator to prioritize subjects
/// that better match user preferences while maintaining schedule feasibility.

/// Calculates preference weights for all subjects in the career schedule.
///
/// This function analyzes each subject against user preferences and assigns
/// numerical weights that influence the probability of selection during
/// schedule generation. Higher weights indicate better matches to user preferences.
///
/// ## Weight Factors
///
/// - **Time Overlap**: +7 points if subject times overlap with preferred hours
/// - **Preferred Days**: +5 points for preferred days, -5 for non-preferred days
/// - **Teacher Preferences**: +10 for selected teachers, -10 for deselected teachers
/// - **Semester Filter**: Only subjects in allowed semesters receive weights
///
/// ## Parameters
///
/// - `careerSchedule`: Complete list of available subjects with schedules
/// - `startHour`: User's preferred start time (HH:mm format)
/// - `endHour`: User's preferred end time (HH:mm format)
/// - `semesters`: List of semesters the user can take
/// - `teachersSelected`: Map of subject names to preferred teacher lists
/// - `teachersDeSelected`: Map of subject names to avoided teacher lists
/// - `preferedDays`: Boolean array for preferred days (Monday=0, Saturday=5)
///
/// ## Returns
/// List of integer weights corresponding to each subject in careerSchedule.
/// Weights of 0 or negative indicate subjects that don't meet constraints.
///
/// ## Example
/// ```dart
/// var weights = calculateWeights(
///   careerSchedule,
///   "8:00",
///   "18:00",
///   [1, 2, 3],
///   {"Math": ["Prof. Smith"]},
///   {"Math": ["Prof. Johnson"]},
///   [true, true, true, true, true, false], // Mon-Fri preferred
/// );
/// ```
List<int> calculateWeights(
  List<List<dynamic>> careerSchedule,
  String startHour,
  String endHour,
  List<int> semesters,
  Map<String, List<String>> teachersSelected,
  Map<String, List<String>> teachersDeSelected,
  List<bool> preferedDays,
) {
  List<int> weights =
      List<int>.filled(careerSchedule.length, 0, growable: false);
  DateTime startTime = fromStringToDateTime(startHour);
  DateTime endTime = fromStringToDateTime(endHour);

  for (var subject in careerSchedule) {
    // Avoid processing null subjects (bug if not handled)
    if (!semesters.contains(subject[0])) {
      continue;
    }
    int weight = 0;

    // Add weight for time overlap with user preferences
    if (subject.length > 5) {
      if (timeOverlap(
        fromStringToDateTime(subject[4]),
        fromStringToDateTime(subject[5]),
        startTime,
        endTime,
      )) {
        weight += 7;
      }

      if (preferedDays[subject[3] - 1]) {
        weight += 5; // Add weight for preferred day
      } else {
        weight -= 5; // Subtract weight for non-preferred day
      }
    } else if (subject.length > 8) {
      if (timeOverlap(
        fromStringToDateTime(subject[7]),
        fromStringToDateTime(subject[8]),
        startTime,
        endTime,
      )) {
        weight += 7;
      }
      if (preferedDays[subject[6] - 1]) {
        weight += 5;
      } else {
        weight -= 5;
      }
    } else if (subject.length > 11) {
      if (timeOverlap(
        fromStringToDateTime(subject[10]),
        fromStringToDateTime(subject[11]),
        startTime,
        endTime,
      )) {
        weight += 7;
      }
      if (preferedDays[subject[9] - 1]) {
        weight += 5;
      } else {
        weight -= 5;
      }
    }

    // Add weight based on semester index
    int indexSemester = semesters.indexOf(subject[0]) + 1;
    weight += (semesters.length - indexSemester) * 2;

    // Add weight based on teacher preference
    if (teachersSelected[subject[1]]!.contains(subject[2])) {
      weight += 10;
    } else if (teachersDeSelected[subject[1]]!.contains(subject[2])) {
      weight -= 10;
    }

    // Assign calculated weight to the corresponding subject
    weights[careerSchedule.indexOf(subject)] = weight;
  }

  return weights;
}

DateTime fromStringToDateTime(String time) {
  DateFormat format = DateFormat('HH:mm');
  return format.parse(time);
}

// All weights assigned per condition are albitrary and can be adjusted
// according to user feedback or testing results.
