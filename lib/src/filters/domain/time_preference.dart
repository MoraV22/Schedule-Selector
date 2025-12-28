class TimePreference {
  final DateTime startTime;
  final DateTime endTime;
  final List<bool> preferredDays;
  TimePreference({
    required this.startTime,
    required this.endTime,
    required this.preferredDays,
  }) : assert(preferredDays.length == 6,
            'preferredDays must have exactly 6 elements');

  bool isPreferredDay(int day) {
    return preferredDays[day];
  }

  bool isWithinPreferredTime(DateTime startTime, DateTime endTime) {
    final startTimeOnly = DateTime(0, 0, 0, startTime.hour, startTime.minute);
    final endTimeOnly = DateTime(0, 0, 0, endTime.hour, endTime.minute);
    return !startTimeOnly.isBefore(this.startTime) &&
        !endTimeOnly.isAfter(this.endTime);
  }

  int getTimeWeight(int day, DateTime startTime, DateTime endTime) {
    int weight = 0;
    if (isPreferredDay(day)) {
      weight += 1;
    }
    if (isWithinPreferredTime(startTime, endTime)) {
      weight += 1;
    }
    return weight;
  }
}
