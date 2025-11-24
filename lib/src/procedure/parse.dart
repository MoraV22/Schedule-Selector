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
///   "8:00",           // startHour
///   "18:00",          // endHour
///   6,                // numSelectedSubjects
///   [],               // preSelectedSubjects
///   {},               // teachersSelected
///   {},               // teachersDeSelected
///   [true, true, true, true, true, false], // preferedDays
///   [],               // preBannedSubjects
///   true,             // filtersSubmitted
/// );
/// ```
///
/// ## Core Functionality
///
/// - **Schedule Generation**: Creates optimized schedules based on preferences
/// - **State Management**: Maintains filter settings and user preferences
/// - **Weight Calculation**: Applies intelligent subject selection algorithms
/// - **Data Processing**: Handles career schedule data and transformations
///
/// ## Key Methods
///
/// - `setCareerSchedule()`: Initialize the master schedule data for the career
/// - `setPeriod()`: Set the entry period and calculate available semesters
/// - `setFixedClasses()`: Set pre-scheduled fixed classes
/// - `setCells()`: Generate schedule grid based on current settings
/// - `getSubjectsXSemesters()`: Organize subjects by semester
/// - `getTeachersXSubject()`: Retrieve all teachers for a specific subject
///
class Parse {
  /// Private constructor for singleton pattern implementation.
  Parse._internal();

  /// Singleton instance of the Parse class.
  static final Parse _instance = Parse._internal();

  /// Factory constructor that returns the singleton instance.
  ///
  /// Returns the same instance every time it's called.
  factory Parse() {
    return _instance;
  }

  /// Master schedule data containing all available courses for the career.
  ///
  /// Each entry contains: [semester, subject, teacher, day1, start1, end1, ...]
  List<List<dynamic>> careerSchedule = [];

  /// Earliest time slot for schedule generation (24-hour format).
  ///
  /// Default: "7:00"
  late String startHour = "7:00";

  /// Latest time slot for schedule generation (24-hour format).
  ///
  /// Default: "21:00"
  late String endHour = "21:00";

  /// Maximum number of subjects to include in the generated schedule.
  ///
  /// Default: 6
  late int numSelectedSubjects = 6;

  /// Academic period identifier (e.g., "2024A").
  ///
  /// Used to calculate available semesters based on entry period.
  late String? period = "";

  /// List of semester numbers available for subject selection.
  ///
  /// Calculated automatically when [period] is set via [setPeriod].
  late List<int> semesters = [];

  /// Map of subject names to lists of preferred teacher names.
  ///
  /// Example: `{"Mathematics": ["Dr. Caballero", "Prof. Torres"]}`
  late Map<String, List<String>> teachersSelected = {};

  /// Map of subject names to lists of teachers to avoid.
  ///
  /// Example: `{"Physics": ["Dr. Matadamas"]}`
  late Map<String, List<String>> teachersDeSelected = {};

  /// Days of the week preference flags [Mon, Tue, Wed, Thu, Fri, Sat].
  ///
  /// `true` indicates the day is preferred, `false` means avoid if possible.
  late List<bool> preferedDays = [];

  /// List of subjects that should not be included in the schedule.
  late List<dynamic> subjectsBanned = [];

  /// List of subjects that must be included in the schedule.
  late List<dynamic> subjectsSelected = [];

  /// Flag indicating whether user filters have been applied.
  late bool filtersSubmitted = false;

  /// Flag to track changes in career or study plan data.
  ///
  /// Used to determine if schedule variables need updating.
  late bool change = false;

  /// Generated schedule containing selected classes.
  ///
  /// Each entry follows the format: [semester, subject, teacher, day1, start1, end1, ...]
  late List<List<dynamic>> classes = [];

  /// Pre-scheduled fixed classes that cannot be moved.
  ///
  /// Format matches [classes] structure.
  late List<List<dynamic>> fixedClasses = [];

  /// Factory constructor to initialize the singleton with parameters.
  ///
  /// This constructor allows setting all filter parameters at once while
  /// maintaining the singleton pattern.
  ///
  /// Parameters:
  /// - [startHour]: Earliest time for classes (e.g., "8:00")
  /// - [endHour]: Latest time for classes (e.g., "18:00")
  /// - [numSelectedSubjects]: Maximum number of subjects to schedule
  /// - [preSelectedSubjects]: Subjects that must be included
  /// - [teachersSelected]: Map of subjects to preferred teachers
  /// - [teachersDeSelected]: Map of subjects to teachers to avoid
  /// - [preferedDays]: Boolean array for day preferences
  /// - [preBannedSubjects]: Subjects to exclude from schedule
  /// - [filtersSubmitted]: Whether filters have been applied
  ///
  /// Returns the singleton instance with updated parameters.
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

  /// Sets the master career schedule data.
  ///
  /// This method should be called first to initialize the schedule system
  /// with all available courses for the career.
  ///
  /// Parameters:
  /// - [careerSchedule]: List of course entries, each containing semester,
  ///   subject name, teacher, and schedule information.
  ///
  /// Example:
  /// ```dart
  /// parse.setCareerSchedule([
  ///   [1, "Mathematics", "Dr. Smith", 1, "8:00", "10:00"],
  ///   [1, "Physics", "Prof. Jones", 2, "10:00", "12:00"],
  /// ]);
  /// ```
  void setCareerSchedule(List<List<dynamic>> careerSchedule) {
    this.careerSchedule = careerSchedule;
  }

  /// Sets the fixed classes that are already scheduled.
  ///
  /// These classes will be included in the final schedule and cannot be moved.
  /// Useful for mandatory activities or pre-registered courses.
  ///
  /// Parameters:
  /// - [fixedClasses]: List of class entries in the same format as [classes].
  void setFixedClasses(List<List<dynamic>> fixedClasses) {
    this.fixedClasses = fixedClasses;
  }

  /// Schedule grid representing time slots across days of the week.
  ///
  /// - Rows: Days of the week (0-5 for Mon-Sat)
  /// - Columns: Time slots (30 slots covering the schedule range)
  /// - Values: Subject identifiers or null for empty slots
  List<List<String?>> cells =
      List.generate(6, (_) => List.generate(30, (_) => null));

  /// Returns the current schedule grid.
  ///
  /// The grid contains subject information positioned by day and time slot.
  ///
  /// Returns a 6x30 matrix where each cell contains either:
  /// - A string with subject and teacher information
  /// - `null` for empty time slots
  List<List<String?>> getCells() {
    return cells;
  }

  /// Returns the earliest time for schedule generation.
  ///
  /// Returns the start hour in 24-hour format (e.g., "8:00").
  String getStartHour() {
    return startHour;
  }

  /// Returns the latest time for schedule generation.
  ///
  /// Returns the end hour in 24-hour format (e.g., "18:00").
  String getEndHour() {
    return endHour;
  }

  /// Returns whether user filters have been submitted.
  ///
  /// Returns `true` if filters are active, `false` otherwise.
  bool getFiltersSubmitted() {
    return filtersSubmitted;
  }

  /// Sets the academic period and calculates available semesters.
  ///
  /// This method determines which semesters are eligible for course selection
  /// based on the entry period.
  ///
  /// Parameters:
  /// - [period]: Academic period identifier (e.g., "2024A", "2024B")
  void setPeriod(String period) {
    this.period = period;
    semesters = semesterRange(period);
  }

  /// Returns the list of generated classes in the current schedule.
  ///
  /// Each class entry contains: [semester, subject, teacher, day1, start1, end1, ...]
  ///
  /// Returns an empty list if [setCells] has not been called yet.
  List<List<dynamic>> getClasses() {
    return classes;
  }

  /// Returns the current day preference settings.
  ///
  /// Returns a list of 6 boolean values representing preferences for
  /// Monday through Saturday.
  List<bool> getPreferedDays() {
    return preferedDays;
  }

  /// Generates the schedule grid based on current settings and preferences.
  ///
  /// This method:
  /// 1. Reinitializes the schedule grid
  /// 2. Calculates subject weights based on preferences
  /// 3. Performs weighted random selection of subjects
  /// 4. Places selected classes in the grid
  ///
  /// Must be called after:
  /// - [setCareerSchedule]
  /// - [setPeriod]
  /// - Setting filter parameters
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

  /// Returns subjects organized by semester.
  ///
  /// Creates a nested list where each sublist contains subjects for a specific
  /// semester. Only includes semesters that are available based on the current period.
  ///
  /// Returns a list of lists, where each inner list contains [semester, subject] pairs.
  ///
  /// Note: Subjects with semester 0 are mapped to semester 8 as a workaround
  /// for incomplete API data.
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

  /// Returns all teachers who teach a specific subject.
  ///
  /// Searches through the career schedule and returns a list of unique
  /// teacher names who teach the given subject.
  ///
  /// Parameters:
  /// - [subjectName]: The name of the subject to search for
  /// - [careerSchedule]: The schedule data to search through
  ///
  /// Returns a list of teacher names (strings) without duplicates.
  ///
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
}
