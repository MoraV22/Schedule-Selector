// ignore_for_file: avoid_print
import 'utils.dart';
import '../data/join_data.dart';
import 'weights.dart';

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

  Future<List<List<dynamic>>> preSelectedWeightedRandomSelection(
  List<List<dynamic>> schedule,
  int size,
  List<int> weights,
  List<dynamic> preSelected,
  List<int> semesters,
) async {
  List<List<dynamic>> selectedClasses = [];
  // Using a Set for faster "contains" checks.
  Set<dynamic> bannedSubjects = {};
  const int maxAttempts = 1000; // Limit to prevent infinite loops.

  // Process preselected classes first.
  for (var pre in preSelected) {
    int attempts = 0;
    bool found = false;
    // Loop until we find a valid candidate for the preselected subject.
    while (!found && attempts < maxAttempts) {
      attempts++;
      int index = maxWeightSubject(weights, schedule, pre[1]);
      var candidate = schedule[index];
      // Check if candidate is valid and not already banned or is not selectable
      if (checkSubject(selectedClasses, candidate,semesters) && !bannedSubjects.contains(candidate)) {
        selectedClasses.add(candidate);
        bannedSubjects.add(candidate);
        found = true;
        weights[index] = -1;
        // Mark this every candidate as checked
      } else {
        bannedSubjects.add(candidate);
        weights[index] = -1;
      }
    }
    // If no valid candidate was found, consider how to handle it:
    if (!found) {
      print("Warning: Unable to select a valid preselected subject for ${pre[1]} after many attempts.");
      // Optionally, you can decide to break out or continue.
      //
      //
    }
  }

  // Reset attempts for the random selection loop.
  int attempts = 0;
  while (selectedClasses.length < size && attempts < maxAttempts) {
    attempts++;
    int index = randomWeightedSelection(weights);
    var candidate = schedule[index];
    if (checkSubject(selectedClasses, candidate,semesters) && !bannedSubjects.contains(candidate)) {
      selectedClasses.add(candidate);
    }
    bannedSubjects.add(candidate);
    weights[index] = -1;
  }

  // Optionally, if attempts reached maxAttempts and size wasn't reached,
  // you could either return what you've got or throw an error.
  //
  //
  if (selectedClasses.length < size) {
    print("Warning: Could only select ${selectedClasses.length} classes out of $size.");
  }

  return selectedClasses;
}


void main() async{
  var schedule=await getCareerSchedule("ICO", "F19");
  var weightsList = calculateWeight(schedule,"08:00", "20:00", [1, 2, 3]);
  var preSelected=[];
  preSelected.add(schedule[0]);
  preSelected.add(schedule[14]);
  var selectedClasses = await preSelectedWeightedRandomSelection(schedule, 5, weightsList, preSelected,[1,2,3]);
  print("Selected Classes:");
  for (var subject in selectedClasses) {
    print(subject);
  }
  selectedClasses = await preSelectedWeightedRandomSelection(schedule, 5, weightsList, preSelected,[1,2,3]);
  print("Selected Classes:\n");
  for (var subject in selectedClasses) {
    print(subject);
  }
}
