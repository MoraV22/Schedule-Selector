// Prefer a single status enum over two booleans.
enum PreferenceLevel { banned, neutral, preferred }

class TeacherPreference {
  final Map<String, PreferenceLevel> preferences;
  TeacherPreference({
    required this.preferences,
  });
  int getTeacherWeight(String teacherName) {
    switch (preferences[teacherName] ?? PreferenceLevel.neutral) {
      case PreferenceLevel.preferred:
        return 2;
      case PreferenceLevel.neutral:
        return 0;
      case PreferenceLevel.banned:
        return -2;
    }
  }
}
