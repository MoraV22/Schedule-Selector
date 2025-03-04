// ignore_for_file: avoid_print

import 'package:excel/excel.dart';
import 'dart:io';

List<List<dynamic>> getSchedule() {
  // Load the workbook
  String filePath="C:\\codeCorner\\proyectoHorario2\\horario\\lib\\procedure\\Plantilla ICO 2025A.xlsx";
  var file = File(filePath);
  var bytes = file.readAsBytesSync();
  var excel = Excel.decodeBytes(bytes);

  // Select the active sheet (first sheet by default)
  var sheet = excel.tables[excel.tables.keys.first]!;
  List<List<dynamic>> schedule = [];

  // Mapping column indices to days
  Map<int, int> days = {3: 1, 5: 2, 7: 3, 9: 4, 11: 5, 13: 6};

  // Iterate over rows and cells
  for (var row in sheet.rows) {
    List<dynamic> subject = [];
    int column = 0;
    for (var cell in row) {
      column++;
      if (cell == null || cell.value == null) continue;
      if (days.containsKey(column)) {
        subject.add(days[column]!); // Add the corresponding day
      }
      subject.add(cell.value.toString()); // Add the cell value
    }
    if(subject.isEmpty){
      continue;
    }
    schedule.add(subject);
  }

  
  print("Scrapping done");
  return schedule;
}

void main() {
  var schedule = getSchedule();
  // Print the schedule
  for (var row in schedule) {
    print("${row}\n${row.length}");
    print("\n");
  }
  print(schedule.length);
  }


// Output without online/offline information:
//[term,subject,teacher,day1,hour1.1,hour1.2,day2,hour2.1,hour2.2]

// Output with online/offline information:
//[term,subject,teacher,day1,hour1.1,hour1.2,online/offline1,day2,hour2.1,hour2.2,online/offline2]