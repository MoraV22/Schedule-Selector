import 'package:intl/intl.dart';
import 'dart:math';

bool sameSubjectCheck(List<dynamic> subject1, List<dynamic> subject2) {
  return subject1[1] == subject2[1];
}

bool timeOverlap(
    DateTime start1, DateTime end1, DateTime start2, DateTime end2) {
  return (start1.isBefore(end2) && end1.isAfter(start2));
}

bool overlappingCheck(List subject1, List subject2) {
  // Initialize a list for matched days
  List<int> indexfOfDays = [3, 6, 9];
  DateFormat format = DateFormat('HH:mm');
  DateTime start1;
  DateTime end1;
  DateTime start2;
  DateTime end2;
  for (int day in indexfOfDays) {
    //known that the day var is the index, is taken as a dynamic pointer
    if (subject1.length > day + 1 && subject2.length > day + 1) {
      //check length of the list
      if (subject1[day] != subject2[day]) {
        //check if the days match
        continue;
      }
      //if it does, then we can check the time
      start1 = format.parse(subject1[day + 1]);
      end1 = format.parse(subject1[day + 2]);
      start2 = format.parse(subject2[day + 1]);
      end2 = format.parse(subject2[day + 2]);
      if (timeOverlap(start1, end1, start2, end2)) {
        return true;
      }
    }
  }
  return false;
}

bool semesterCheck(List<int> semesters, List subject) {
  // Check if the subject's semester is in the list of semesters
  if (semesters.contains(subject[0])) {
    return true;
  }
  return false;
}

String stringDateTimeFormat(String time) {
  // Check if the time string ends with ":0" and add a "0" if necessary
  if (RegExp(r"^\d{1,2}:\d{1}$").hasMatch(time)) {
    return "${time}0";
  }
  return time;
}

String fromDoubleToStringTime(double time) {
  // Check if the time is a whole number
  if (time % 1 == 0) {
    return "${time.toInt()}:00";
  } else {
    return "${time.toInt()}:30";
  }
}

// from the horas list, get the index of the input time
int indexOfTime(String time) {
  final List<String> horas = List.generate(30, (index) {
    int hour = 7 + (index ~/ 2);
    String minute = (index % 2 == 0) ? '00' : '30';
    return '$hour:$minute';
  });
  return horas.indexOf(time);
}

//Check overlapping, redundance and semester range constraints
bool checkSubject(var subjects, var subjectParam, List<int> semesters) {
  if (!semesterCheck(semesters, subjectParam)) {
    return false;
  }
  for (var subjectVar in subjects) {
    if (sameSubjectCheck(subjectParam, subjectVar) ||
        overlappingCheck(subjectParam, subjectVar)) {
      return false;
    }
  }
  return true;
}

//Get the max weight from subjects named 'name'
int maxWeightSubject(
    List<int> weights, List<List<dynamic>> careerSchedule, String name) {
  int max = 0, index = 0;
  for (int i = 0; i < careerSchedule.length; i++) {
    if (careerSchedule[i][1] == name) {
      if (weights[i] > max) {
        max = weights[i];
        index = i;
      }
    }
  }
  return index;
}

//Select a random subject from the list of subjects
//taking into account the weights
int randomWeightedSelection(List<int> weights) {
  Random rand = Random();
  int totalWeight =
      weights.fold(0, (sum, weight) => sum + weight); // Calculate total weight

  if (totalWeight <= 0) {
    if (weights.any((element) => element > 0)) {
      return weights.indexWhere((weight) =>
          weight > 0); // Return the index of the first positive weight
    } else {
      return -1; // Return -1 if there are no weights
    }
  }

  int randomValue = rand
      .nextInt(totalWeight); // Generate a random value within the total weight
  int runningTotal = 0;

  for (int i = 0; i < weights.length; i++) {
    runningTotal += weights[i];
    if (randomValue < runningTotal) {
      return i; // Return the index of the selected subject
    }
  }

  // Fallback: If no selection is made, return the index of the maximum weight
  return weights.indexWhere(
      (weight) => weight == weights.reduce((a, b) => a > b ? a : b));
}

//according to the period, get the semesters
//that are accessible
List<int> semesterRange(String period) {
  List<String> periods = List.generate(
    30, // Generate items from 2025A to 2010B
    (index) {
      int year = 2025 - ((index) ~/ 2);
      String semester = (index % 2 == 0) ? "B" : "A";
      return '$year$semester'; // Return the formatted string
    },
  );
  int startIndex = periods.indexOf(period);
  int semestersPassed = startIndex + 3; // Adjust for reverse order
  List<int> semesters = [];
  for (int i = 1; i <= semestersPassed; i++) {
    if (i > 10) {
      break;
    }
    semesters.add(i);
  }
  return semesters;
}

//From the time string, get the index
//according a calendar 7am to 9pm
int timeToIndex(String time) {
  List<String> parts = time.split(':');
  int hour = int.parse(parts[0]);
  int minute = int.parse(parts[1]);

  // Assuming the schedule starts at 7:00 AM and each interval is 30 minutes
  int startHour = 7;
  int index = (hour - startHour) * 2 + (minute ~/ 30);
  return index;
}

DateTime fromStringToDateTime(String time) {
  DateFormat format = DateFormat('HH:mm');
  return format.parse(time);
}

//Set the class in the events list
//in a specific column
void setClass(int column, List<List<String?>> events, String start, String end,
    String subjectName) {
  int startIndex = timeToIndex(start);
  int endIndex = timeToIndex(end);
  for (int i = startIndex; i < endIndex; i++) {
    events[column][i] = subjectName;
  }
}

bool findListfromLIST(List<dynamic> list, List<dynamic> item) {
  for (int i = 0; i < list.length; i++) {
    if (list[i].length >= item.length &&
        list[i].sublist(0, item.length).toString() == item.toString()) {
      return true;
    }
  }
  return false;
}

void removeListFromList(List<dynamic> list, List<dynamic> item) {
  list.removeWhere((element) =>
      element.length == item.length &&
      element.asMap().entries.every((entry) => entry.value == item[entry.key]));
}

bool checkIfBanned(List<dynamic> preBannedSubjects, List<dynamic> candidate) {
  for (var banned in preBannedSubjects) {
    if (banned[1] == candidate[1]) {
      return true; // The candidate is banned
    }
  }
  return false; // The candidate is not banned
}

String formatTime(double value) {
  int hour = value.floor();
  int minute = ((value - hour) * 60).round();
  return '$hour:${minute.toString().padLeft(2, '0')}';
}

Map<String, int> getColorLabels(List<List<String?>> cells) {
  Map<String, int> colorLabels = {};
  int label = 1;
  for (var row in cells) {
    for (var cell in row) {
      if (cell != null) {
        if (!colorLabels.containsKey(cell)) {
          colorLabels[cell] = label; // Assign a new label
          label++;
        }
      }
    }
  }
  return colorLabels;
}

int getColor(int n) {
  const colors = [
    0xFFFF0000, // Red
    0xFF0000FF, // Blue
    0xFF00FF00, // Green
    0xFFFFA500, // Orange
    0xFF800080, // Purple
    0xFFFFFF00, // Yellow
    0xFF00FFFF, // Cyan
    0xFFFF69B4, // Pink
    0xFF008080, // Teal
    0xFF4B0082, // Indigo
    0xFFFFFFFF, // White
    0xFFFFC107, // Amber
  ];

  return colors[n];
}
