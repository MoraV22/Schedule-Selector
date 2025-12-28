import 'package:schedule_selector/src/filters/domain/classes_preference.dart';
import 'package:schedule_selector/src/filters/domain/semester_preference.dart';
import 'package:schedule_selector/src/filters/domain/teacher_preference.dart';
import 'package:schedule_selector/src/filters/domain/time_preference.dart';
import 'package:schedule_selector/src/schedule/domain/class_entity.dart';

class WeightService {
  Map<int, int> calculateWeights(
      List<ClassEntity> classes,
      SemesterPreference semesterPreference,
      TeacherPreference teacherPreference,
      TimePreference timePreference,
      ClassesPreference classesPreference) {
    Map<int, int> weights = {};
    for (var classEntity in classes) {
      int weight = 0;
      weight += semesterPreference.getSemesterWeight(classEntity.semester);
      weight += classesPreference.getClassWeight(classEntity.className);
      weight += teacherPreference.getTeacherWeight(classEntity.teacherName);
      for (var slot in classEntity.timeSlots) {
        weight += timePreference.getTimeWeight(
            slot.day, slot.startTime, slot.endTime);
      }
      weights[classEntity.id] = weight;
    }
    return weights;
  }
}
