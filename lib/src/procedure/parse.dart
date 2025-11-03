// ignore_for_file: avoid_print
import 'package:schedule_selector/src/procedure/selector.dart';
import 'package:schedule_selector/src/procedure/weights.dart';
import 'package:schedule_selector/src/procedure/utils.dart';

/// Core singleton class that manages schedule generation and application state.
///
/// The `Parse` class serves as the central controller for the schedule selector
/// system, handling all schedule generation logic, state management, and
/// coordination between different components.
///
/// ## Singleton Pattern
///
/// This class implements the singleton pattern to ensure consistent state
/// across the application:
///
/// ```dart
/// // Get the singleton instance
/// final parse = Parse();
///
/// // Or initialize with parameters
/// final parse = Parse.withParameters(
///   startHour: "8:00",
///   endHour: "18:00",
///   subjectsToTake: 6,
///   preSelectedSubjects: [],
///   teachersSelected: {},
///   teachersDeSelected: {},
///   preferedDays: [true, true, true, true, true, false],
///   preBannedSubjects: [],
///   filtersSubmitted: true,
/// );
/// ```
///
/// ## Core Functionality
///
/// - **Schedule Generation**: Creates optimized schedules based on preferences
/// - **State Management**: Maintains filter settings and user preferences
/// - **Conflict Detection**: Prevents overlapping subjects and constraints
/// - **Weight Calculation**: Applies intelligent subject selection algorithms
/// - **Data Processing**: Handles career schedule data and transformations
///
/// ## Key Methods
///
/// - `setCareerSchedule()`: Initialize the master schedule data
/// - `setPeriod()`: Set the entry period and calculate available semesters
/// - `setFilters()`: Apply user preferences and constraints
/// - `getSchedule()`: Generate and return optimized schedule
/// - `getSubjectsBySemesters()`: Organize subjects by semester
/// - `refreshSchedule()`: Regenerate schedule with current settings
class Parse {
  Parse._internal();
  // Private constructor for singleton
  static final Parse _instance = Parse._internal();
  // Factory constructor with no parameters
  factory Parse() {
    return _instance;
  }

  List<List<dynamic>> careerSchedule = [];
  late String startHour = "7:00";
  late String endHour = "21:00";
  late int numSelectedSubjects = 6;
  late String? period = "";
  late List<int> semesters = [];
  late Map<String, List<String>> teachersSelected = {};
  late Map<String, List<String>> teachersDeSelected = {};
  late List<bool> preferedDays = [];
  late List<dynamic> subjectsBanned = [];
  late List<dynamic> subjectsSelected = [];
  late bool filtersSubmitted = false;
  late bool change = false;
  late List<List<dynamic>> classes = [];
  late List<List<dynamic>> fixedClasses = [];
  //keep track of a change in career or study plan
  //to know if we need to update the schedule var

  // Factory constructor to return the same instance with parameters
  factory Parse.withParameters(
      String startHour,
      String endHour,
      int numSelectedSubjects,
      List<dynamic> preSelectedSubjects,
      Map<String, List<String>> teachersSelected,
      Map<String, List<String>> teachersDeSelected,
      List<bool> preferedDays,
      List<dynamic> preBannedSubjects,
      bool filtersSubmitted) {
    _instance.startHour = startHour;
    _instance.endHour = endHour;
    _instance.numSelectedSubjects = numSelectedSubjects;
    _instance.subjectsSelected = preSelectedSubjects;
    _instance.teachersSelected = teachersSelected;
    _instance.teachersDeSelected = teachersDeSelected;
    _instance.preferedDays = preferedDays;
    _instance.subjectsBanned = preBannedSubjects;
    _instance.filtersSubmitted = filtersSubmitted;
    return _instance;
  }

  void setCareerSchedule(List<List<dynamic>> careerSchedule) {
    this.careerSchedule = careerSchedule;
  }

  void setFixedClasses(List<List<dynamic>> fixedClasses) {
    this.fixedClasses = fixedClasses;
  }

  // Initialize events with null values
  // which represent empty slots
  List<List<String?>> cells =
      List.generate(6, (_) => List.generate(30, (_) => null));

  List<List<String?>> getCells() {
    return cells;
  }

  String getStartHour() {
    return startHour;
  }

  String getEndHour() {
    return endHour;
  }

  bool getFiltersSubmitted() {
    return filtersSubmitted;
  }

  void setPeriod(String period) {
    this.period = period;
    semesters = semesterRange(period);
  }

  List<List<dynamic>> getClasses() {
    return classes;
  }

  List<bool> getPreferedDays() {
    return preferedDays;
  }

  void setCells() {
    // Reinitialize events with null values
    cells = List.generate(6, (_) => List.generate(30, (_) => null));
    List<int> weights = calculateWeights(careerSchedule, startHour, endHour,
        semesters, teachersSelected, teachersDeSelected, preferedDays);
    classes = weightedRandomSelection(careerSchedule, numSelectedSubjects,
        weights, subjectsSelected, semesters, subjectsBanned, fixedClasses);
    List<int> indexOfDays = [3, 6, 9];
    //those are the indexes of the days in every subject
    //of the career schedule
    for (List<dynamic> subject in classes) {
      for (int day in indexOfDays) {
        if (subject.length > day + 1) {
          String start = subject[day + 1];
          String end = subject[day + 2];
          String subjectPlaceholder = "${subject[1]}\n${subject[2]}";
          int column = subject[day];
          setClass(column - 1, cells, start, end, subjectPlaceholder);
        }
      }
    }
  }

  List<List<dynamic>> getSubjectsXSemesters() {
    List<int> semesters = semesterRange(period!);
    List<dynamic> subject = [];
    //list of subjects to be added
    List<List<dynamic>> selected = List.generate(semesters.length, (_) => []);
    //list of lists to store the subjects
    //for each admisible semester
    //according to the user input
    for (var subjectIn in careerSchedule) {
      //if the period is 0, set it to 8 as agreed
      //this is a workaround for the API uncompleted data
      int index = subjectIn[0] - 1;
      int currentSemester = subjectIn[0];
      if (subjectIn[0] == 0) {
        subjectIn[0] = 8;
      }
      //check if the semester is in the list of possible semesters
      if (semesters.contains(subjectIn[0])) {
        subject.add(subjectIn[0]);
        subject.add(subjectIn[1]);
        //it is added in the list of subjects
        //according to the semester without repetition
        if (!selected[index].any((semesterSubject) =>
            semesterSubject[0] == currentSemester &&
            semesterSubject[1] == subjectIn[1])) {
          selected[index].add(subject);
        }
        subject = [];
      }
    }
    return selected;
  }

  List<String> getTeachersXSubject(
      String subjectName, List<List<dynamic>> careerSchedule) {
    List<String> teachers = [];
    for (var sameSubject in careerSchedule) {
      if (sameSubject[1] == subjectName) {
        String teacher = sameSubject[2];
        if (!teachers.contains(teacher)) {
          teachers.add(teacher);
        }
      }
    }
    return teachers;
  }

  void testWeights(List<List<dynamic>> careerSchedule, List<int> weights) {
    for (var subject in careerSchedule) {
      int index = careerSchedule.indexOf(subject);
      print("Subject: ${subject[1]}, Weight: ${weights[index]}");
    }
  }
}
