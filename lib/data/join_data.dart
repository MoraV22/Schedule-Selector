// ignore_for_file: avoid_print

import 'package:horario/data/subject_data.dart';
import 'package:horario/procedure/utils.dart';

Future<List<List<dynamic>>> getCareerSchedule(String career,String studyPlan) async {
  SubjectData subjectData = SubjectData();
  dynamic careerSubjects = await subjectData.subjectsByCareerAndStudyPlan(career, studyPlan);
  careerSubjects = careerSubjects['data'];
  List<List<dynamic>> schedule = [];

  // Batch size limits the number of subjects processed concurrently.
  const int batchSize = 5;
  for (int i = 0; i < careerSubjects.length; i += batchSize) {
    // Create a batch of subjects.
    var batch = careerSubjects.sublist(
      i,
      (i + batchSize) > careerSubjects.length ? careerSubjects.length : (i + batchSize),
    );

    // Process each subject in the batch concurrently.
    await Future.wait(batch.map<Future<void>>((subject) async {
      // Get schedule data for this subject.
      if (subject['periodo'] == 0) {
          subject['periodo'] = 8;
        }
      dynamic groupsData = await subjectData.scheduleByKeySubject(subject['clave']);
      groupsData = groupsData['data'];

      // Process each group concurrently.
      await Future.wait(groupsData.map<Future<void>>((group) async {
        // Get teacher data for the group.
        dynamic teacherData = await subjectData.teachersByRFC(group['docente']);
        teacherData = teacherData['data'];

        // Build a row for the schedule.
        List<dynamic> row = [];
        

        row.add(subject['periodo']);
        row.add(subject['nombre']);
        row.add("${teacherData['nombre']} ${teacherData['primer_apellido']} ${teacherData['segundo_apellido']}");

        // Process each schedule entry (day and its times).
        for (var day in group['horarios']) {
          row.add(day['dia']);
          row.add(stringDateTimeFormat("${day['hora_inicial']}:${day['minutos_inicial']}"));
          row.add(stringDateTimeFormat("${day['hora_final']}:${day['minutos_final']}"));
        }
        schedule.add(row);
      }).toList());
    }).toList());
  }
  return schedule;
}


void main() async {
  var stopwatch = Stopwatch()..start();
  var schedule = await getCareerSchedule("ICO", "F19");
  stopwatch.stop();
  print('getSchedule executed in ${stopwatch.elapsedMilliseconds} ms');
  for (var row in schedule) {
    print(row);
  }
}

// Output:
// getSchedule executed in 115973 ms
// Output with V2 (5):
// getSchedule executed in 12469 ms
// Output with V3:
// getSchedule executed in 60997 ms

// Output without online/offline information:
//[term,subject,teacher,day1,hour1.1,hour1.2,day2,hour2.1,hour2.2,day3,hour3.1,hour3.2]

// Output with online/offline information:
//[term,subject,teacher,day1,hour1.1,hour1.2,online/offline1,day2,hour2.1,hour2.2,online/offline2]