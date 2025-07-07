// ignore_for_file: avoid_print
import 'package:schedule_selector/src/procedure/utils.dart';

/// Calculates weights for each subject in the career schedule based on user preferences.
/// [careerSchedule]: List of subjects with their schedules.
/// [startPreference]: User's preferred start time.
/// [endPreference]: User's preferred end time.
/// [semesters]: List of semesters the user is interested in.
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
    // Avoid processing null subjects (bug)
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
    weight += indexSemester * 2;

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
