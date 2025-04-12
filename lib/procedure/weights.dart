// ignore_for_file: avoid_print
import 'package:horario/data/join_data.dart';
import 'utils.dart';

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
) {
  List<int> weights = List<int>.filled(careerSchedule.length, 0, growable: false);
  DateTime startTimePreference = fromStringToDateTime(startPreference);
  DateTime endTimePreference = fromStringToDateTime(endPreference);

  for (var subject in careerSchedule) {
    int weight = 0;

    // Add weight for time overlap with user preferences
    switch (subject.length) {
      case 6:
        if (timeOverlap(
          fromStringToDateTime(subject[4]),
          fromStringToDateTime(subject[5]),
          startTimePreference,
          endTimePreference,
        )) {
          weight += 7;
        }
        break;
      case 9:
        if (timeOverlap(
          fromStringToDateTime(subject[7]),
          fromStringToDateTime(subject[8]),
          startTimePreference,
          endTimePreference,
        )) {
          weight += 7;
        }
        break;
      case 12:
        if (timeOverlap(
          fromStringToDateTime(subject[10]),
          fromStringToDateTime(subject[11]),
          startTimePreference,
          endTimePreference,
        )) {
          weight += 7;
        }
        break;
    }

    // Add weight based on semester index
    int? indexSemester = semesters.contains(subject[0]) ? semesters.indexOf(subject[0]) + 1 : null;
    if (indexSemester != null) {
      weight += indexSemester * 2;
    }

    // Assign calculated weight to the corresponding subject
    weights[careerSchedule.indexOf(subject)] = weight;
  }

  return weights;
}

void main() async {
  var stopwatch = Stopwatch()..start();

  // Fetch the career schedule
  var schedule = await getCareerSchedule("ICO", "F19");

  // Calculate weights based on user preferences
  var weightsList = calculateWeight(schedule, "12:00", "17:00", [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);

  stopwatch.stop();

  // Print the schedule with weights
  for (int i = 0; i < schedule.length; i++) {
    print("${schedule[i][1]}: ${weightsList[i]}");
  }

  print('Executed in ${stopwatch.elapsedMilliseconds} ms');
}

