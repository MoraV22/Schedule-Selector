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

  bool isWithinPreferredTime(DateTime time) {
    final timeOnly = DateTime(0, 1, 1, time.hour, time.minute);
    return !timeOnly.isBefore(startTime) && !timeOnly.isAfter(endTime);
  }

  int getTimeWeight(int day, DateTime time) {
    int weight = 0;
    if (isPreferredDay(day)) {
      weight += 1;
    }
    if (isWithinPreferredTime(time)) {
      weight += 1;
    }
    return weight;
  }
}
