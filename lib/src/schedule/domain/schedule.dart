import 'class_entity.dart';

class Schedule {
  final int fitness;
  final List<ClassEntity> classes;
  Schedule({
    required this.fitness,
    required this.classes,
  }) : assert(classes.length >= 3 && classes.length <= 12,
            'Schedule must have between 3 and 12 classes');
}
