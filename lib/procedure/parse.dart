// ignore_for_file: avoid_print
import 'package:horario/procedure/selector.dart';
import 'package:horario/procedure/weights.dart';
import 'package:horario/data/join_data.dart';
import 'package:horario/data/subject_data.dart';
import 'package:horario/procedure/utils.dart';
class Parse {
  // Private constructor for singleton
  static final Parse _instance = Parse._internal();

  Parse._internal();

  // Factory constructor with no parameters
  factory Parse() {
    return _instance;
  }

  // Factory constructor to return the same instance with parameters
  factory Parse.withParameters(String startHour, String endHour, int subjectsToTake, List<dynamic> preSelectedSubjects) {
    _instance.startHourPreference = startHour;
    _instance.endHourPreference = endHour;
    _instance.subjectsToTake = subjectsToTake;
    _instance.preSelectedSubjects = preSelectedSubjects;

    return _instance;
  }

  List<List<dynamic>> careerSchedule = [];

  void setSchedule(List<List<dynamic>> careerSchedule) {
    this.careerSchedule = careerSchedule;
  }

  // Initialize events with null values
  // which represent empty slots
  List<List<String?>> events = List.generate(6, (_) => List.generate(30, (_) => null));
  
  List<List<String?>> getEvents() {
    return events;
  }

  String getStartHour() {
    return startHourPreference;
  }
  
  String getEndHour() {
    return endHourPreference;
  }
  

  String career = "ICO"; // Initialize with a default value
  late String startHourPreference;
  late String endHourPreference;
  late int subjectsToTake;
  late String? period="";
  late List<int> semesters = [];
  late String studyPlan="F19";
  bool change = false;
  //keep track of a change in career or study plan
  //to know if we need to update the schedule var
  late List<dynamic> preSelectedSubjects=[];

  void setCareer(String career) {
    if (this.career != career) {
      change = true;
    } else {
      change = false;
    }
    this.career = career;
  }
  
  void setStudyPlan(String studyPlan) { 
    if (this.studyPlan != studyPlan) {
      change = true;
    } else {
      change = false;
    }
    this.studyPlan = studyPlan;
  }

  void setPeriod(String period) {
    this.period = period;
    semesters=semesterRange(period);
  }

  Future<List<List<String?>>> setEvents() async {
    if (careerSchedule.isEmpty || change) {
      careerSchedule = await getCareerSchedule(career, studyPlan);
      change=false;
    }
    // Reinitialize events with null values
    events = List.generate(6, (_) => List.generate(30, (_) => null));
    List<int> weightsList =calculateWeight(careerSchedule,startHourPreference,endHourPreference,semesters);
    List<List<dynamic>> classes = await preSelectedWeightedRandomSelection(careerSchedule,
    subjectsToTake, weightsList,preSelectedSubjects,semesters);
    List<int> indexOfDays = [3, 6, 9];
    //those are the indexes of the days in every subject 
    //of the career schedule
    for (List<dynamic> subject in classes) {
      for (int day in indexOfDays) {
        if (subject.length > day + 1) {
          String start = subject[day + 1];
          String end = subject[day + 2];
          String subjectPlaceholder = "Semestre:${subject[0]}\n${subject[1]}\n${subject[2]}";
          int column = subject[day];
          setClass(column - 1, events, start, end, subjectPlaceholder);
        }
      }
    }
    return events;
  }
 
  Future<List<List<dynamic>>> getSubjectsBySemesters() async{
    SubjectData dataObject = SubjectData();
    dynamic careerSubjectsResponse = await dataObject.subjectsByCareerAndStudyPlan(career, studyPlan);
    careerSubjectsResponse = careerSubjectsResponse['data'];
    List<int> semesters = semesterRange(period!);
    List<dynamic> subject = [];
    //list of subjects to be added
    List<List<dynamic>> selected=List.generate(semesters.length, (_) => []);
    //list of lists to store the subjects
    //for each admisible semester
    //according to the user input
    for (var subjectIn in careerSubjectsResponse){
      //if the period is 0, set it to 8 as agreed 
      //this is a workaround for the API data
      if(subjectIn['periodo']==0){
        subjectIn['periodo']=8;
      }
      //check if the semester is in the list of possible semesters
      if(semesters.contains(subjectIn['periodo'])){
        subject.add(subjectIn['clave']);
      subject.add(subjectIn['nombre']);
            subject.add(subjectIn['periodo']);
            //it is added in the list of subjects
            //according to the semester
            selected[subjectIn['periodo']-1].add(subject);
            subject = [];        
      }else{
        continue;
      }
      
    }
    return selected;
  }
  
}


void main() async {
  Parse parse = Parse.withParameters("10:00", "17:00", 5, ["LINC02","Compiladores","Hector Torres Aguilar"]);
  parse.setPeriod("2024B");
  var schedule = await getCareerSchedule("ICO", "F19");
  parse.setSchedule(schedule);
  var events = await parse.setEvents();
  for (var event in events) {
    print(event);
  }
  print("Events\n");
  parse.setEvents();
  events = parse.getEvents();
  for (var event in events) {
    print(event);
}
}