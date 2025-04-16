// ignore_for_file: avoid_print

import 'package:intl/intl.dart';
import 'dart:math';

bool sameSubjectCheck(List<dynamic> subject1, List<dynamic> subject2) {
  return subject1[1] == subject2[1];
}

bool timeOverlap(DateTime start1, DateTime end1, DateTime start2, DateTime end2) {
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
  }else {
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

//Get the max weight from subjects named 'name'
int maxWeightSubject(List<int> weights,List<List<dynamic>> careerSchedule, String name){
    int max=0,index=0;
    for(int i=0;i<careerSchedule.length;i++){
      if(careerSchedule[i][1]==name){
        if(weights[i]>max){
          max=weights[i];
          index=i;
        }
      }
    }
    return index;
  }

//Select a random subject from the list of subjects
//taking into account the weights
int randomWeightedSelection(List<int> weights) {
  Random rand = Random();
  int totalWeight = weights.fold(0, (sum, weight) => sum + weight); // Calculate total weight
  int randomValue = rand.nextInt(totalWeight); // Generate a random value within the total weight
  int runningTotal = 0;

  for (int i = 0; i < weights.length; i++) {
    runningTotal += weights[i];
    if (randomValue < runningTotal) {
      return i; // Return the index of the selected subject
    }
  }

  // Fallback: If no selection is made, return the index of the maximum weight
  return weights.indexWhere((weight) => weight == weights.reduce((a, b) => a > b ? a : b));
}

//according to the period, get the semesters
//that are accessible
List<int> semesterRange(String period) {
    List<String> periods =List.generate(
                      30, // Generate items from 2025A to 2010B
                      (index) {
                        int year = 2025 - ((index+1) ~/ 2);
                        String semester = (index % 2 == 0) ? "A" : "B";
        return '$year$semester'; // Return the formatted string
      },
    );
    int startIndex = periods.indexOf(period);
    int semestersPassed = startIndex + 1; // Adjust for reverse order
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
void setClass(int column, List<List<String?>> events, String start, String end, String subjectName) {
    int startIndex = timeToIndex(start);
    int endIndex = timeToIndex(end);
    for (int i = startIndex; i < endIndex; i++) {
      events[column][i] = subjectName;
    }

}
void main() {
  print(stringDateTimeFormat("13:0"));  // Should print "13:00"
  print(stringDateTimeFormat("13:30")); // Should print "13:30"
  print(stringDateTimeFormat("3:30"));  // Should print "3:30"
  print(stringDateTimeFormat("8:0"));   // Should print "8:00"
}
//[5, CIRCUITOS ELECTRICOS Y ELECTRONICOS, GUTIERREZ ALVA JESUS, 1, 07:00, 09:00, 3, 07:00, 09:00, 5, 07:00, 09:00]
//12
//Ideas for additional constraints:
/*
Maximum Hours per Day: Ensure that a student or teacher does not exceed a certain number of hours per day.

Minimum Break Time: Ensure there is a minimum break time between consecutive classes.

Subject Frequency: Ensure that a subject does not occur more than a certain number of times per week.

Teacher Availability: Ensure that a teacher is available for the scheduled time slots.

Room Availability: Ensure that a room is available for the scheduled time slots.
*/