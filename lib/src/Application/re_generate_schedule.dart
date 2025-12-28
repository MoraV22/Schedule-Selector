import 'package:schedule_selector/src/filters/domain/classes_preference.dart';
import 'package:schedule_selector/src/filters/domain/semester_preference.dart';
import 'package:schedule_selector/src/filters/domain/teacher_preference.dart';
import 'package:schedule_selector/src/filters/domain/time_preference.dart';
import 'package:schedule_selector/src/schedule/domain/class_entity.dart';
import 'package:schedule_selector/src/filters/domain/weight_service.dart';
import 'dart:math';

import 'package:schedule_selector/src/schedule/domain/schedule.dart';

class ReGenerateSchedule {
  Schedule execute(
      {required List<ClassEntity> allClasses,
      required ClassesPreference classesPreference,
      required SemesterPreference semesterPreference,
      required TeacherPreference teacherPreference,
      required TimePreference timePreference,
      required int seed}) {
    final random = Random(seed);

    final filteredClasses = allClasses.where((ClassEntity classEntity) {
      if (!semesterPreference.semesterAvailable(classEntity.semester)) {
        return false;
      }
      if (semesterPreference.isPreferred(classEntity.semester)) {
        return false;
      }
      return true;
    }).toList();

    Map<int, int> weights = WeightService().calculateWeights(
        filteredClasses,
        semesterPreference,
        teacherPreference,
        timePreference,
        classesPreference);

    List<ClassEntity> classSchedule = [];

    for (var classEntity in allClasses) {
      if (classesPreference.fixedClasses.containsKey(classEntity.id) &&
          classesPreference.fixedClasses[classEntity.id] == true) {
        classSchedule.add(classEntity);
      }
    }

    while (classesPreference.classesForSemester != classSchedule.length) {
      ClassEntity selectedClass =
          _pickWithWeight(filteredClasses, weights, random);
      if (classSchedule.any((c) => c.conflictsWith(selectedClass))) {
        continue;
      }
      classSchedule.add(selectedClass);
    }
    Schedule schedule = Schedule(classes: classSchedule);

    return schedule;
  }

  ClassEntity _pickWithWeight(
      List<ClassEntity> classes, Map<int, int> weights, Random random) {
    int totalWeight = weights.values.fold(0, (a, b) => a + b);
    int randomValue = random.nextInt(totalWeight);
    int cumulativeWeight = 0;

    for (var classEntity in classes) {
      cumulativeWeight += weights[classEntity.id]!;
      if (randomValue < cumulativeWeight) {
        return classEntity;
      }
    }
    return classes.last; // Fallback
  }
}
