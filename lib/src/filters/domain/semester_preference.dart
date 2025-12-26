import 'dart:math';

class SemesterPreference {
  final int currentSemester;
  final List<bool> preferredSemesters; // Force filter, not optional
  SemesterPreference({
    required this.currentSemester,
    required this.preferredSemesters,
  }) : assert(preferredSemesters.length == 10,
            'preferredSemesters must have exactly 10 elements');

  bool semesterAvailable(int semester) {
    return semester <= currentSemester + 2;
  }

  bool isPreferred(int semester) {
    return preferredSemesters[semester - 1];
  }

  int getSemesterWeight(int semester) {
    int maxWeight = 1;
    double iValue = currentSemester * .2;
    return (-(pow(0.2 * semester - iValue, 2)) + maxWeight).round();
    // This describe a inverted parabola where the vertex is at currentSemester
    // and the value decreases as we move away from it.
  }
}
