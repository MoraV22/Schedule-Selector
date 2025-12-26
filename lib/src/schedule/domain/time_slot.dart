class TimeSlot {
  final int day;
  final DateTime startTime;
  final DateTime endTime;

  TimeSlot({
    required this.day,
    required this.startTime,
    required this.endTime,
  })  : assert(day >= 0 && day <= 6,
            'Day must be between 0 (Sunday) and 6 (Saturday)'),
        assert(startTime.isBefore(endTime), 'startTime must be before endTime'),
        assert(
            startTime.isAfter(DateTime(0, 1, 1, 7, 0)) &&
                endTime.isBefore(DateTime(0, 1, 1, 21, 0)),
            'startTime and endTime must be within a working hours (7:00 - 21:00)');

  bool overlapsWith(TimeSlot other) {
    if (day != other.day) return false;
    return startTime.isBefore(other.endTime) &&
        other.startTime.isBefore(endTime);
  }
}
