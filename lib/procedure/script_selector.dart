// ignore_for_file: avoid_print

import 'dart:math';
import 'package:horario/procedure/weights.dart';
import 'strong_constraints.dart';
import '../data/join_data.dart';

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

class ScriptSelector {

  Future<List<List<dynamic>>> selectClassesRandomly(List<List<dynamic>> schedule,int classNumber) async{
    
    // Set the random seed using the current time in microseconds
    var random = Random(DateTime.now().microsecondsSinceEpoch);

    List<List<dynamic>> classesSelected = [];

    while (classesSelected.length < classNumber) {
      // Select a possible class using a random index
      var possibleClass = schedule[random.nextInt(schedule.length)];

      // A boolean to know if the class should be added
      bool append = true;

      // Iterating over the final list to check conditions
      for (var subject in classesSelected) {
        if (sameSubjectCheck(possibleClass, subject) || overlappingCheck(possibleClass, subject)) {
          append = false;
          break;
        }
      }
      // If no conflicts, add the class to the selected list
      if (append) {
        classesSelected.add(possibleClass);
      }
    }
    return classesSelected;
  }

  Future<List<List<dynamic>>> weightedRandomSelection(List<List<dynamic>> schedule,int size,List<int> weights) async{
  List<List<dynamic>> selectedClasses = [];
  Random rand = Random();

  // Precompute weights

  int totalWeight = weights.reduce((a, b) => a + b);

  // Select subjects until the desired size is reached
  while (selectedClasses.length < size) {
    // Step 1: Generate a random number and use cumulative weights
    int randomValue = rand.nextInt(totalWeight);
    int runningTotal = 0;
    List<dynamic>? selectedSubject;

    for (int i = 0; i < schedule.length; i++) {
      runningTotal += weights[i];
      if (randomValue < runningTotal) {
        selectedSubject = schedule[i];
        break;
      }
    }

    // Step 2: Validate constraints
    bool isValid = true;
    if (selectedSubject != null) {
      for (var addedSubject in selectedClasses) {
        if (sameSubjectCheck(selectedSubject, addedSubject) || overlappingCheck(selectedSubject, addedSubject)) {
          isValid = false;
          break;
        }
      }
    }

    // Step 3: Add the subject if valid
    if (isValid && selectedSubject != null) {
      selectedClasses.add(selectedSubject);

      // Adjust weights to avoid reselection of the same subject
      int index = schedule.indexOf(selectedSubject);
      totalWeight -= weights[index];
      weights[index] = 0; // Effectively "removes" the subject from selection
    }
  }

  return selectedClasses;
}

int randomWeightedSelection(List<int> weights) {
  Random rand = Random();
  int totalWeight = weights.reduce((a, b) => a + b);
  int randomValue = rand.nextInt(totalWeight);
  int runningTotal = 0;
  for (int i = 0; i < weights.length; i++) {
    runningTotal += weights[i];
    if (randomValue < runningTotal) {
      return i;
    }
  }
  var maxWeight = weights.reduce(max);
  return weights.indexOf(maxWeight);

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
      // Check if candidate is valid and not already banned.
      if (checkSubject(selectedClasses, candidate,semesters) && !bannedSubjects.contains(candidate)) {
        selectedClasses.add(candidate);
        bannedSubjects.add(candidate);
        found = true;
        // Mark the weight as used.
        weights[index] = -1;
      } else {
        // Ban this candidate and mark its weight as used.
        bannedSubjects.add(candidate);
        weights[index] = -1;
      }
    }
    // If no valid candidate was found, consider how to handle it:
    if (!found) {
      print("Warning: Unable to select a valid preselected subject for ${pre[1]} after many attempts.");
      // Optionally, you can decide to break out or continue.
    }
  }

  // Reset attempts for the random selection loop.
  int attempts = 0;
  while (selectedClasses.length < size && attempts < maxAttempts) {
    attempts++;
    int index = randomWeightedSelection(weights);
    var candidate = schedule[index];
    // Only add if the candidate passes the checks.
    if (checkSubject(selectedClasses, candidate,semesters) && !bannedSubjects.contains(candidate)) {
      selectedClasses.add(candidate);
    }
    bannedSubjects.add(candidate);
    weights[index] = -1;
  }

  // Optionally, if attempts reached maxAttempts and size wasn't reached,
  // you could either return what you've got or throw an error.
  if (selectedClasses.length < size) {
    print("Warning: Could only select ${selectedClasses.length} classes out of $size.");
  }

  return selectedClasses;
}

  int maxWeightSubject(List<int> weights,List<List<dynamic>> schedule, String name){
    int max=0,index=0;
    for(int i=0;i<schedule.length;i++){
      if(schedule[i][1]==name){
        if(weights[i]>max){
          max=weights[i];
          index=i;
        }
      }
    }
    return index;
  }

  bool checkSubject(var subjects,var subject1,List<int> semesters){
    if(!semesterCheck(semesters, subject1)){
      return false;
    }
    for(var subject in subjects){
      if(sameSubjectCheck(subject1, subject) || overlappingCheck(subject1, subject)){
        return false;
      }
    }
    return true;
  }
}

void main() async{
  ScriptSelector scriptSelector = ScriptSelector();
  var schedule=await getScheduleV2("ICO", "F19");
  print("Schedule");
  var weights = Weights("10:00", "17:00", null);
  var weightsList = weights.calculateWeight(schedule);
  var preSelected=[];
  preSelected.add(schedule[0]);
  preSelected.add(schedule[6]);
  var selectedClasses = await scriptSelector.preSelectedWeightedRandomSelection(schedule, 5, weightsList, preSelected,[1,2,3]);
  print("Selected Classes:");
  for (var subject in selectedClasses) {
    print(subject);
  }
}
