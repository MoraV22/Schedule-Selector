import 'time_slot.dart';

class ClassEntity {
  final int id;
  final String className;
  final int semester;
  final List<TimeSlot> timeSlots;
  final String teacherName;

  ClassEntity({
    required this.id,
    required this.className,
    required this.semester,
    required this.timeSlots,
    required this.teacherName,
  }) : assert(timeSlots.isNotEmpty, 'timeSlots cannot be empty');

  bool conflictsWith(ClassEntity other) {
    if (other.className == className) {
      return true;
    }
    return timeSlots.any((slot) =>
        other.timeSlots.any((otherSlot) => slot.overlapsWith(otherSlot)));
  }
}
