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

  ClassEntity fix() {
    return ClassEntity(
      id: id,
      className: className,
      semester: semester,
      timeSlots: timeSlots,
      teacherName: teacherName,
    );
  }

  ClassEntity unfix() {
    return ClassEntity(
      id: id,
      className: className,
      semester: semester,
      timeSlots: timeSlots,
      teacherName: teacherName,
    );
  }

  ClassEntity setWeight(int weight) {
    return ClassEntity(
      id: id,
      className: className,
      semester: semester,
      timeSlots: timeSlots,
      teacherName: teacherName,
    );
  }

  bool conflictsWith(ClassEntity other) {
    return timeSlots.any((slot) =>
        other.timeSlots.any((otherSlot) => slot.overlapsWith(otherSlot)));
  }
}
