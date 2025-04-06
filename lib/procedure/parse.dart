// ignore_for_file: avoid_print
import 'package:horario/procedure/script_selector.dart';
import 'package:horario/procedure/weights.dart';
import 'package:horario/data/join_data.dart';
import 'package:horario/data/subject_data.dart';
class Parse {
  // Private constructor for singleton
  static final Parse _instance = Parse._internal();

  Parse._internal();

  // Factory constructor to return the same instance
  factory Parse() {
    return _instance;
  }

  List<List<dynamic>> schedule = [];
  void setSchedule(List<List<dynamic>> schedule) {
    this.schedule = schedule;
  }

  List<List<String?>> events = List.generate(6, (_) => List.generate(30, (_) => null));
  List<List<String?>> getEvents() {
    return events;
  }

  String career = "ICO"; // Initialize with a default value
  late String startHour;
  late String endHour;
  late int subjectsNumber;
  late String? period="";
  late List<int> semesters = [];
  late String studyPlan="F19";
  late bool change = false;
  late List<dynamic> preSelectedSubjects=[];

  String getStartHour() {
    return startHour;
  }
  String getEndHour() {
    return endHour;
  }
  void setCareer(String career) {
    if (this.career != career) {
      change = true;
    } else {
      change = false;
    }
    this.career = career;
  }

  void setPeriod(String period) {
    this.period = period;
    setSemesters(semesterRange());
  }

  void setPreSelectedSubjects(List<dynamic> preSelectedSubjects){
    this.preSelectedSubjects=preSelectedSubjects;
  }

  void setStartHour(String startHour) {
    this.startHour = startHour;
  }

  void setEndHour(String endHour) {
    this.endHour = endHour;
  }

  void setSemesters(List<int> semesters) {
    this.semesters = semesters;
  }

  void setSubjectsNumber(int subjectsNumber) {
    this.subjectsNumber = subjectsNumber;
  }

  void setStudyPlan(String studyPlan) { 
    if (this.studyPlan != studyPlan) {
      change = true;
    } else {
      change = false;
    }
    this.studyPlan = studyPlan;
  }

  Future<List<List<String?>>> setEvents() async {
    if (schedule.isEmpty || change) {
      schedule = await getScheduleV2(career, studyPlan);
      change=false;
    }
    events = List.generate(6, (_) => List.generate(30, (_) => null));
    ScriptSelector scriptSelector = ScriptSelector(); // Singleton instance
    Weights weights = Weights(startHour, endHour,null);
    List<int> weightsList = weights.calculateWeight(schedule);
    List<List<dynamic>> classes = await scriptSelector.preSelectedWeightedRandomSelection(schedule, subjectsNumber, weightsList,preSelectedSubjects,semesters);
    List<int> indexOfDays = [3, 6, 9];
    for (List<dynamic> subject in classes) {
      for (int day in indexOfDays) {
        if (subject.length > day + 1) {
          String start = subject[day + 1];
          String end = subject[day + 2];
          String subjectName = "Semestre:${subject[0]}\n${subject[1]}\n${subject[2]}";
          int column = subject[day];
          setClass(column - 1, events, start, end, subjectName);
        }
      }
    }
    return events;
  }

  int timeToIndex(String time) {
    List<String> parts = time.split(':');
    int hour = int.parse(parts[0]);
    int minute = int.parse(parts[1]);

    // Assuming the schedule starts at 7:00 AM and each interval is 30 minutes
    int startHour = 7;
    int index = (hour - startHour) * 2 + (minute ~/ 30);
    return index;
  }

  String truncateString(String str, int maxLength) {
    if (str.length <= maxLength) {
      return str;
    } else {
      return '${str.substring(0, maxLength)}...';
    }
  }

  void setClass(int column, List<List<String?>> events, String start, String end, String subjectName) {
    int startIndex = timeToIndex(start);
    int endIndex = timeToIndex(end);
    for (int i = startIndex; i < endIndex; i++) {
      events[column][i] = subjectName;
    }
  }

  Future<List<dynamic>> getSubjects() async{
    SubjectData subjectData = SubjectData();
    var careerSubjectsResponse = await subjectData.subjectsByCareerAndStudyPlan(career, studyPlan);
    careerSubjectsResponse = careerSubjectsResponse['data'];
    List<dynamic> subject = [];
    List<dynamic> selected=[];
    for (var subjectTest in careerSubjectsResponse) {
      subject.add(subjectTest['clave']);
      subject.add(subjectTest['nombre']);
      subject.add(subjectTest['periodo']);
      selected.add(subject);
      subject = [];
      
    }
    return selected;
  }
  Future<List<List<dynamic>>> getSubjectsBySemesters() async{
    SubjectData subjectData = SubjectData();
    var careerSubjectsResponse = await subjectData.subjectsByCareerAndStudyPlan(career, studyPlan);
    careerSubjectsResponse = careerSubjectsResponse['data'];
    List<int> semesters = semesterRange();
    List<dynamic> subject = [];
    List<List<dynamic>> selected=List.generate(semesters.length, (_) => []);
    for (var subjectIn in careerSubjectsResponse){
      if(subjectIn['periodo']==0){
        subjectIn['periodo']=8;
      }
      if(semesters.contains(subjectIn['periodo'])){
        subject.add(subjectIn['clave']);
      subject.add(subjectIn['nombre']);
            subject.add(subjectIn['periodo']);
            selected[subjectIn['periodo']-1].add(subject);
            subject = [];        
      }else{
        continue;
      }
      
    }
    
    return selected;
  }

  List<int> semesterRange() {
  List<String> periods = List.generate(
                    21, // Generate items from 2015A to 2025A
                    (index) {
                      int year = 2015 + (index ~/ 2);
                      String semester = (index % 2 == 0) ? "A" : "B";
                      return '$year$semester'; // Return the formatted string
                    }
  );
  int startIndex = periods.indexOf(period!);
  int semestersPassed= periods.indexOf(periods.last)-startIndex+3;
  List<int> semesters = [];
  for(int i=1;i<=semestersPassed;i++){
    if(i>10){
      break;
    }
    semesters.add(i);
  }
  return semesters;
  }
 
}


void main() async {
  Parse parse = Parse();
  parse.setPeriod("2024B");
  var schedule = await getScheduleV2("ICO", "F19");
  parse.setSchedule(schedule);
  parse.setStartHour("10:00");
  parse.setEndHour("17:00");
  parse.setSubjectsNumber(5);

  var events = await parse.setEvents();
  for (var event in events) {
    print(event);
  }
}