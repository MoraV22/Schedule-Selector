class TimeSlot {
  final int day;
  final String startTime;
  final String endTime;
  TimeSlot({
    required this.day,
    required this.startTime,
    required this.endTime,
  }) : assert(day >= 0 && day <= 6,
            'Day must be between 0 (Sunday) and 6 (Saturday)');
}
