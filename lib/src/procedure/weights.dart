// ignore_for_file: avoid_print
import 'package:schedule_selector/src/procedure/utils.dart';

/// Calculates weights for each subject in the career schedule based on user preferences.
/// [careerSchedule]: List of subjects with their schedules.
/// [startPreference]: User's preferred start time.
/// [endPreference]: User's preferred end time.
/// [semesters]: List of semesters the user is interested in.
List<int> calculateWeight(
  List<List<dynamic>> careerSchedule,
  String startPreference,
  String endPreference,
  List<int> semesters,
  Map<String, String> teachersSelected,
  Map<String, String> teachersDeSelected,
  List<bool> preferedDays,
) {
  List<int> weights =
      List<int>.filled(careerSchedule.length, 0, growable: false);
  DateTime startTimePreference = fromStringToDateTime(startPreference);
  DateTime endTimePreference = fromStringToDateTime(endPreference);

  for (var subject in careerSchedule) {
    int weight = 0;

    // Add weight for time overlap with user preferences
    if (subject.length < 7) {
      if (timeOverlap(
        fromStringToDateTime(subject[4]),
        fromStringToDateTime(subject[5]),
        startTimePreference,
        endTimePreference,
      )) {
        weight += 7;
      }

      if (preferedDays[subject[3] - 1]) {
        weight += 5; // Add weight for preferred day
      } else {
        weight -= 5; // Subtract weight for non-preferred day
      }
    } else if (subject.length < 10) {
      if (timeOverlap(
        fromStringToDateTime(subject[7]),
        fromStringToDateTime(subject[8]),
        startTimePreference,
        endTimePreference,
      )) {
        weight += 7;
      }
      if (preferedDays[subject[6] - 1]) {
        weight += 5;
      } else {
        weight -= 5;
      }
    } else if (subject.length < 13) {
      if (timeOverlap(
        fromStringToDateTime(subject[10]),
        fromStringToDateTime(subject[11]),
        startTimePreference,
        endTimePreference,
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
    int? indexSemester = semesters.contains(subject[0])
        ? semesters.indexOf(subject[0]) + 1
        : null;
    if (indexSemester != null) {
      weight += indexSemester * 2;
    }

    // Add weight based on teacher preference
    if (teachersSelected[subject[1]] == subject[2]) {
      weight += 7;
    } else if (teachersDeSelected[subject[1]] == subject[2]) {
      weight -= 7;
    }

    // Assign calculated weight to the corresponding subject
    weights[careerSchedule.indexOf(subject)] = weight;
  }

  return weights;
}
