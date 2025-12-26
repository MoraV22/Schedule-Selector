import 'class_entity.dart';

class Schedule {
  final int fitness;
  final List<ClassEntity> classes;
  Schedule({
    this.fitness = 0,
    required this.classes,
  });

  Schedule setFitness(int fitness) {
    return Schedule(
      fitness: fitness,
      classes: classes,
    );
  }
}
