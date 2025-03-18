// ignore_for_file: avoid_print

import 'package:horario/data/subject_data.dart';
import 'package:horario/procedure/strong_constraints.dart';

Future<List<List<dynamic>>> getSchedule(String career) async {
  var subjectData = SubjectData();
  var careerSubjects = await subjectData.subjectsByCareer(career);
  careerSubjects = careerSubjects['data'];
  var schedule = <List<dynamic>>[];

    for(var subject in careerSubjects){
    List<dynamic> row = [];
    var groupsData = await subjectData.scheduleByKeySubject(subject['clave']);
    groupsData = groupsData['data'];
    for (var group in groupsData) {
      var teacherData = await subjectData.teachersByRFC(group['docente']);
      teacherData = teacherData['data'];
      row.add(subject['periodo']);
      row.add(subject['nombre']);
      row.add("${teacherData['nombre']} ${teacherData['primer_apellido']} ${teacherData['segundo_apellido']}");
      for (var day in group['horarios']) {
        row.add(day['dia']);
        row.add(fromStringToDateTime("${day['hora_inicial']}:${day['minutos_inicial']}"));
        row.add(fromStringToDateTime("${day['hora_final']}:${day['minutos_final']}"));
      }
      schedule.add(row);
      row = [];
    }
}
  return schedule;
}

void main() async {
  SubjectData subjectData = SubjectData();
  var careerSubjects = await subjectData.subjectsByCareer("ICO");
  careerSubjects = careerSubjects['data'];
  var stopwatch = Stopwatch()..start(); 
  //await Future.wait(careerSubjects.map<Future<void>>((subject) async {
//  }).toList());
  print(await getSchedule("ICO"));
  stopwatch.stop();
  print('getSchedule executed in ${stopwatch.elapsedMilliseconds} ms');
}

// Output:
// getSchedule executed in 115973 ms
// Output with one Future.wait:
// getSchedule executed in  ms

// Output without online/offline information:
//[term,subject,teacher,day1,hour1.1,hour1.2,day2,hour2.1,hour2.2,day3,hour3.1,hour3.2]

// Output with online/offline information:
//[term,subject,teacher,day1,hour1.1,hour1.2,online/offline1,day2,hour2.1,hour2.2,online/offline2]