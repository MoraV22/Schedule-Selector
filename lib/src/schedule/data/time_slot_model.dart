import '../../schedule/domain/time_slot.dart';
class TimeSlotModel {
  final int day;
  final DateTime startTime;
  final DateTime endTime;

  TimeSlotModel({
    required this.day,
    required this.startTime,
    required this.endTime,
  });

  factory TimeSlotModel.fromData(int day, String start, String end) {
    return TimeSlotModel(
      day: day,
      startTime: DateTime.parse(start),
      endTime: DateTime.parse(end),
    );
  }

  TimeSlot toEntity() {
    return TimeSlot(
      day: day,
      startTime: startTime,
      endTime: endTime,
    );
  } 
}