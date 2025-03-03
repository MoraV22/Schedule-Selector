// ignore_for_file: avoid_print

import 'package:horario/procedure/scrapping.dart';
import 'package:intl/intl.dart';

bool sameSubjectCheck(List<dynamic>subject1,List<dynamic>subject2){
  return subject1[1] == subject2[1];
}

bool overlappingCheck(List subject1, List subject2) {
  // Initialize a list for matched days
  List<int> days = [];

  // Time format for parsing the string times (e.g. 8:00 or 21:00)
  DateFormat format = DateFormat("HH:mm");

  // Check if the classes are on the same day based on indexes 3,6 and 9
  if (subject1[3] == subject2[3]) {
    // If the first day matches, append 1 to days
    days.add(1);
  } else if (subject1.length>7 && subject2.length>7 && subject2[6] == subject1[6]) {
    // If the second day matches, append 2 to days
    days.add(2);
  } else if(subject1.length>11 && subject2.length>11 && subject2[9] == subject1[9]){
    days.add(3);
  }else{
    // If no day matches, return false immediately
    return false;
  }

  // Check for overlapping based on the matched day
  if (days[0] == 1) {
    // If they match on the first day, compare hours using indexes 5 and 4
    DateTime start1 = format.parse(subject1[4]);
    DateTime end1 = format.parse(subject1[5]);
    DateTime start2 = format.parse(subject2[4]);
    DateTime end2 = format.parse(subject2[5]);

    // Check for overlapping times
    if ((start1.isAfter(start2) && start1.isBefore(end2)) || 
        (start1 == start2 && end1 == end2)) {
      return true;
    }
    if (start2.isAfter(start1) && start2.isBefore(end1)) {
      return true;
    }
  } else if (days[1] == 2) {
    // If they match on the second day, compare hours using indexes 6 and 7
    DateTime start1 = format.parse(subject1[7]);
    DateTime end1 = format.parse(subject1[8]);
    DateTime start2 = format.parse(subject2[7]);
    DateTime end2 = format.parse(subject2[8]);

    // Check for overlapping times
    if ((start1.isAfter(start2) && start1.isBefore(end2)) || 
        (start1 == start2 && end1 == end2)) {
      return true;
    }
    if (start2.isAfter(start1) && start2.isBefore(end1)) {
      return true;
    }
  }else if(days[2]==3){
    DateTime start1 = format.parse(subject1[10]);
    DateTime end1 = format.parse(subject1[11]);
    DateTime start2 = format.parse(subject2[10]);
    DateTime end2 = format.parse(subject2[11]);

    // Check for overlapping times
    if ((start1.isAfter(start2) && start1.isBefore(end2)) || 
        (start1 == start2 && end1 == end2)) {
      return true;
    }
    if (start2.isAfter(start1) && start2.isBefore(end1)) {
      return true;
    }
  }

  // If there are more than one matched days (for additional comparisons)
  if (days.length > 1) {
    DateTime start1 = format.parse(subject1[8]);
    DateTime end1 = format.parse(subject1[9]);
    DateTime start2 = format.parse(subject2[8]);
    DateTime end2 = format.parse(subject2[9]);

    // Check for overlapping times
    if ((start1.isAfter(start2) && start1.isBefore(end2)) || 
        (start1 == start2 && end1 == end2)) {
      return true;
    }
    if (start2.isAfter(start1) && start2.isBefore(end1)) {
      return true;
    }
  }

  // If no overlap is found
  return false;
}

 bool timeOverlap(DateTime start1, DateTime end1, DateTime start2, DateTime end2) {
    return (start1.isBefore(end2) && end1.isAfter(start2));
  }

void main(){
  final List<List<dynamic>> schedule=getSchedule();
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