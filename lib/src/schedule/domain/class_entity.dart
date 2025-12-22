import 'time_slot.dart';
import '../../filters/domain/teacher.dart';

class ClassEntity {
  final int id;
  final String className;
  final int semester;
  final List<TimeSlot> timeSlots;
  final Teacher teacher;
  bool isFixed;
  ClassEntity({
    required this.id,
    required this.className,
    required this.semester,
    required this.timeSlots,
    required this.teacher,
    this.isFixed = false,
  });
  void setFixed(bool fixed) {
    isFixed = fixed;
  }
}
