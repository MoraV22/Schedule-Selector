import 'package:schedule_selector/src/data/fetch.dart';

Future<List<List<dynamic>>> getSchedule(String id) async {
  var subjectData = SubjectData();
  var careerSubjects = await subjectData.subjectsByCareer(id);
  var schedule = <List<dynamic>>[];
  for (var subject in careerSubjects) {
    List<dynamic> row = [];
    var groupsData =
        await subjectData.scheduleByKeySubject(subject["materia"]['clave']);
    row.add(subject["materia"]['semestre']);
    row.add(subject["materia"]['nombre']);
    for (var group in groupsData) {
      var teacherData = await subjectData.teachersByRFC(group['profesor']);

      if (row.length < 3) {
        row.add(
            "${teacherData["profesor"]['nombre']} ${teacherData["profesor"]['apellido_paterno']} ${teacherData["profesor"]['apellido_materno']}");
      }
      row.add(group["horario"]['dia']);
      row.add(("${group['horario']['hora_inicio']}"));
      row.add(("${group['horario']['hora_fin']}"));
    }
    schedule.add(row);
    row = [];
  }
  return schedule;
}




// Output without online/offline information:
//[term,subject,teacher,day1,hour1.1,hour1.2,day2,hour2.1,hour2.2]

// Output with online/offline information:
//[term,subject,teacher,day1,hour1.1,hour1.2,online/offline1,day2,hour2.1,hour2.2,online/offline2]