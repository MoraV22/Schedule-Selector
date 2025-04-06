// ignore_for_file: avoid_print

import 'package:intl/intl.dart';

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

String fromStringToDateTime(String time) {
  // Check if the time string ends with ":0" and add a "0" if necessary
  if (RegExp(r"^\d{1,2}:\d{1}$").hasMatch(time)) {
    return "${time}0";
  }
  return time;
}

String fromDoubleToDateTime(double time) {
  // Check if the time is a whole number
  if (time % 1 == 0) {
    return "${time.toInt()}:00";
  }else {
    return "${time.toInt()}:30";
  }
}

int indexOfTime(String time) {
  final List<String> horas = List.generate(30, (index) {
      int hour = 7 + (index ~/ 2);
      String minute = (index % 2 == 0) ? '00' : '30';
      return '$hour:$minute';
    });
    return horas.indexOf(time); 
}
void main() {
  print(fromStringToDateTime("13:0"));  // Should print "13:00"
  print(fromStringToDateTime("13:30")); // Should print "13:30"
  print(fromStringToDateTime("3:30"));  // Should print "3:30"
  print(fromStringToDateTime("8:0"));   // Should print "8:00"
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