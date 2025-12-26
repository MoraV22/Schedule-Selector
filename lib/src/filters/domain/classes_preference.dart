import 'teacher_preference.dart';

class ClassesPreference {
  final int classesForSemester;
  final List<String>
      selectedClasses; //which subjects the user would like to take
  final List<TeacherPreference> teachers;
  ClassesPreference({
    required this.classesForSemester,
    required this.selectedClasses,
    required this.teachers,
  }) : assert(classesForSemester >= 3 && classesForSemester <= 12,
            'classesForSemester must be between 3 and 12');

  bool isClassSelected(String className) {
    return selectedClasses.contains(className);
  }

  bool tooManyClassesSelected(int classes) {
    return classes > classesForSemester;
  }

  int getClassWeight(String subject) {
    if (selectedClasses.contains(subject)) {
      return 1;
    } else {
      return 0;
    }
  }
}
