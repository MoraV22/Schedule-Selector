import 'package:schedule_selector/src/filters/domain/classes_preference.dart';
import 'package:schedule_selector/src/filters/domain/semester_preference.dart';
import 'package:schedule_selector/src/filters/domain/teacher_preference.dart';
import 'package:schedule_selector/src/filters/domain/time_preference.dart';
import 'package:schedule_selector/src/schedule/domain/class_entity.dart';

class GenerateSchedule {
  List<ClassEntity> execute(
      {required List<ClassEntity> allClasses,
      required ClassesPreference classesPreference,
      required SemesterPreference semesterPreference,
      required TeacherPreference teacherPreference,
      required TimePreference timePreference,
      required int seed}) {
    return [];
  }
}
