// ignore_for_file: avoid_print
import 'dart:math';
import 'package:horario/procedure/script_selector.dart';

Future<List<List<String?>>> fromScheduletoEvents() async { 
  ScriptSelector scriptSelector = ScriptSelector(); // Singleton instance
  List<List<dynamic>> classes = await scriptSelector.selectClassesRandomly(Random().nextInt(12) + 1);
  List<List<String?>> events = List.generate(6, (_) => List.generate(30, (_) => null));
  List<int> indexOfDays = [3, 6, 9];
  for (List<dynamic> subject in classes) {
    for (int day in indexOfDays) {
      if (subject.length > day + 1) {
        String start = subject[day + 1];
        String end = subject[day + 2];
        String subjectName = "Semestre:${subject[0]}\n${subject[1]}\n${subject[2]}";
        int column = subject[day];
        setClass(column - 1, events, start, end, subjectName);
      }
    }
  }
  return events;
}

int timeToIndex(String time) {
  List<String> parts = time.split(':');
  int hour = int.parse(parts[0]);
  int minute = int.parse(parts[1]);

  // Assuming the schedule starts at 7:00 AM and each interval is 30 minutes
  int startHour = 7;
  int index = (hour - startHour) * 2 + (minute ~/ 30);
  return index;
}

String truncateString(String str, int maxLength) {
  if (str.length <= maxLength) {
    return str;
  } else {
    return '${str.substring(0, maxLength)}...';
  }
}

void setClass(int column, List<List<String?>> events, String start, String end, String subjectName) {
  int startIndex = timeToIndex(start);
  int endIndex = timeToIndex(end);
  for (int i = startIndex; i < endIndex; i++) {
    events[column][i] = subjectName;
  }
}

void main() async {
  List<List<String?>> events = await fromScheduletoEvents();
  for (int i = 0; i < events.length; i++) {
    print(events[i]);
  }
  print(events.length);
}