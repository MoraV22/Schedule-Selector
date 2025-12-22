class Teacher {
  final String id;
  final String name;
  final bool prefered;
  final bool banned;

  Teacher(
      {required this.id,
      required this.name,
      this.prefered = false,
      this.banned = false});
}
