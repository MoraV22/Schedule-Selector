import 'teacher.dart';

class ClassesPreference {
  final int classesForSemester;
  final List<String> selectedClasses;
  final List<Teacher> teachers;
  ClassesPreference({
    required this.classesForSemester,
    required this.selectedClasses,
    required this.teachers,
  }) : assert(classesForSemester >= 3 && classesForSemester <= 12,
            'classesForSemester must be between 3 and 12');
}
