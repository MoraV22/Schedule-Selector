class TeacherPreference {
  final String name;
  final bool prefered;
  final bool banned;

  TeacherPreference(
      {required this.name, this.prefered = false, this.banned = false})
      : assert(!(prefered && banned),
            'A teacher cannot be both prefered and banned');
  int getWeight() {
    if (prefered) return 1;
    if (banned) return -1;
    return 0;
  }
}
