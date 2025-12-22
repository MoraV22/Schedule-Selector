class TimePreference {
  final String stratTime;
  final String endTime;
  final List<bool> preferredDays;
  TimePreference({
    required this.stratTime,
    required this.endTime,
    required this.preferredDays,
  }) : assert(preferredDays.length == 6,
            'preferredDays must have exactly 6 elements');
}
