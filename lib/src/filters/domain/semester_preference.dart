class SemesterPreference {
  final String initPeriod;
  final List<bool> preferredSemesters;
  SemesterPreference({
    required this.initPeriod,
    required this.preferredSemesters,
  }) : assert(preferredSemesters.length == 10,
            'preferredSemesters must have exactly 10 elements');
}
