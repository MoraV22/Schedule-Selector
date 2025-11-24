import 'package:schedule_selector/src/data/fetch.dart';

// This function returns a list of lists containing the schedule information for a given career ID.
// Each inner list contains the term, subject name, teacher's full name, and schedule details,
// using the same format as in all the other parts of the application.
Future<List<List<dynamic>>> getSchedule(String id) async {
  var subjectData = SubjectData();
  var careerSubjects = await subjectData.subjectsByCareer(id);
  // Gets the information for each subject in the career
  var schedule = <List<dynamic>>[];
  for (var subject in careerSubjects) {
    // For each subject, get its schedule and teacher information
    List<dynamic> row = [];
    var groupsData =
        await subjectData.scheduleByKeySubject(subject["materia"]['clave']);
    row.add(subject["materia"]['semestre']);
    row.add(subject["materia"]['nombre']);
    for (var group in groupsData) {
      var teacherData = await subjectData.teachersByRFC(group['profesor']);

      // Add teacher's full name if not already added (as teacher data goes at third position, use length check)
      if (row.length < 3) {
        row.add(
            "${teacherData["profesor"]['nombre']} ${teacherData["profesor"]['apellido_paterno']} ${teacherData["profesor"]['apellido_materno']}");
      }

      // Add schedule details: day, start time, end time
      row.add(group["horario"]['dia']);
      row.add(("${group['horario']['hora_inicio']}"));
      row.add(("${group['horario']['hora_fin']}"));
    }
    schedule.add(row);
    row = [];
  }
  return schedule;
}

// Output to get
//[term,subject,teacher,day1,hour1.1,hour1.2,day2,hour2.1,hour2.2]
