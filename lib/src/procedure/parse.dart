// ignore_for_file: avoid_print
import 'package:schedule_selector/src/procedure/selector.dart';
import 'package:schedule_selector/src/procedure/weights.dart';
import 'package:schedule_selector/src/procedure/utils.dart';

class Parse {
  // Private constructor for singleton
  static final Parse _instance = Parse._internal();

  Parse._internal();

  // Factory constructor with no parameters
  factory Parse() {
    return _instance;
  }

  // Factory constructor to return the same instance with parameters
  factory Parse.withParameters(
      String startHour,
      String endHour,
      int subjectsToTake,
      List<dynamic> preSelectedSubjects,
      Map<String, List<String>> teachersSelected,
      Map<String, List<String>> teachersDeSelected,
      List<bool> preferedDays,
      List<dynamic> preBannedSubjects) {
    _instance.startHourPreference = startHour;
    _instance.endHourPreference = endHour;
    _instance.subjectsToTake = subjectsToTake;
    _instance.preSelectedSubjects = preSelectedSubjects;
    _instance.teachersSelected = teachersSelected;
    _instance.teachersDeSelected = teachersDeSelected;
    _instance.preferedDays = preferedDays;
    _instance.preBannedSubjects = preBannedSubjects;
    return _instance;
  }

  List<List<dynamic>> careerSchedule = [];

  void setCareerSchedule(List<List<dynamic>> careerSchedule) {
    this.careerSchedule = careerSchedule;
  }

  // Initialize events with null values
  // which represent empty slots
  List<List<String?>> events =
      List.generate(6, (_) => List.generate(30, (_) => null));

  List<List<String?>> getEvents() {
    return events;
  }

  String getStartHour() {
    return startHourPreference;
  }

  String getEndHour() {
    return endHourPreference;
  }

  late String startHourPreference;
  late String endHourPreference;
  late int subjectsToTake;
  late String? period = "";
  late List<int> semesters = [];
  late Map<String, List<String>> teachersSelected = {};
  late Map<String, List<String>> teachersDeSelected = {};
  late List<bool> preferedDays = [];
  late List<dynamic> preBannedSubjects = [];
  bool change = false;
  //keep track of a change in career or study plan
  //to know if we need to update the schedule var
  late List<dynamic> preSelectedSubjects = [];

  void setPeriod(String period) {
    this.period = period;
    semesters = semesterRange(period);
  }

  List<List<String?>> setEvents() {
    // Reinitialize events with null values
    events = List.generate(6, (_) => List.generate(30, (_) => null));
    List<int> weightsList = calculateWeight(
        careerSchedule,
        startHourPreference,
        endHourPreference,
        semesters,
        teachersSelected,
        teachersDeSelected,
        preferedDays);
    List<List<dynamic>> classes = preSelectedWeightedRandomSelection(
        careerSchedule,
        subjectsToTake,
        weightsList,
        preSelectedSubjects,
        semesters,
        preBannedSubjects);
    List<int> indexOfDays = [3, 6, 9];
    //those are the indexes of the days in every subject
    //of the career schedule
    for (List<dynamic> subject in classes) {
      for (int day in indexOfDays) {
        if (subject.length > day + 1) {
          String start = subject[day + 1];
          String end = subject[day + 2];
          String subjectPlaceholder =
              "Semestre:${subject[0]}\n${subject[1]}\n${subject[2]}";
          int column = subject[day];
          setClass(column - 1, events, start, end, subjectPlaceholder);
        }
      }
    }
    return events;
  }

  List<List<dynamic>> getSubjectsBySemesters() {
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
      } else {
        continue;
      }
    }
    return selected;
  }

  List<String> getTeachersForSubject(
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
