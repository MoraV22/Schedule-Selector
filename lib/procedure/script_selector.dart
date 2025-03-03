// ignore_for_file: avoid_print

import 'dart:math';
import 'strong_constrainst.dart';
import 'scrapping.dart';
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


List<List<dynamic>> selectClassesRandomly(int classNumber) {
  var schedule = getSchedule();
  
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
      if (subject == possibleClass) {
        append = false;
        break;
      } else if (overlappingCheck(subject, possibleClass)) {
        append = false;
        break;
      } else if (sameSubjectCheck(subject, possibleClass)) {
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

//Unused function
List<List<dynamic>> weightedRandomSelection(List<List<dynamic>> schedule, int size) {
  List<List<dynamic>> selectedClasses = [];
  Random rand = Random();

  // Precompute weights
  List<int> weights = calculateWeight(schedule).keys.toList();
  //addind the soft constraint of, of which semester if preferable choose classes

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

List<List<dynamic>> weightedOnlySelection(List<List<dynamic>> schedule, int size) {
  List<List<dynamic>> selectedClasses = [];
  Map<int,List<dynamic>> relations = calculateWeight(schedule);
  int keyOfMaxWeight;
  List<dynamic> testSubject;
  while (selectedClasses.length < size) {
    keyOfMaxWeight = relations.keys.reduce((a, b) => a > b ? a : b);
    testSubject=relations[keyOfMaxWeight]!;
    for(List<dynamic> loopSubject in selectedClasses){
      if(!sameSubjectCheck(loopSubject, testSubject)){
        if(!overlappingCheck(testSubject, loopSubject)){
          selectedClasses.add(testSubject);
          relations.remove(keyOfMaxWeight);
          break;
        }
      }
    }  
  relations.remove(keyOfMaxWeight);
  }
  return selectedClasses;
}

void main() {
  var schedule=getSchedule();
  var classes=weightedOnlySelection(schedule, 6);
}
