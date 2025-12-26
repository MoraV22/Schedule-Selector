import './../domain/time_slot.dart';
import 'time_slot_model.dart';
import './../domain/class_entity.dart';

class ClassModel {
  final int id;
  final String className;
  final int semester;
  final List<TimeSlot> timeSlots;
  final String teacherName;

  ClassModel({
    required this.id,
    required this.className,
    required this.semester,
    required this.timeSlots,
    required this.teacherName,
  });

  factory ClassModel.fromList(
      List<dynamic> subject, int id, bool isFixed, int weight) {
    return ClassModel(
      id: id,
      className: subject[1] as String,
      semester: subject[0] as int,
      timeSlots: _getFromSubject(subject),
      teacherName: subject[2] as String,
    );
  }

  static List<TimeSlot> _getFromSubject(List<dynamic> subject) {
    List<TimeSlot> slots = [];
    for (int i = 0; i < (subject.length - 3) ~/ 3; i++) {
      slots.add(TimeSlotModel.fromData(
        subject[3 + i * 3] as int,
        subject[4 + i * 3] as String,
        subject[5 + i * 3] as String,
      ).toEntity());
    }
    return slots;
  }

  ClassEntity toEntity() {
    return ClassEntity(
      id: id,
      className: className,
      semester: semester,
      timeSlots: timeSlots,
      teacherName: teacherName,
    );
  }
}
