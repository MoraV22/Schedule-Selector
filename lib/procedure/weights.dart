// ignore_for_file: avoid_print 
import 'package:horario/data/join_data.dart';

import 'strong_constraints.dart';

  class Weights{
  Weights(this.startPreference, this.endPreference, int? semester);

  late String startPreference;
  late String endPreference;
  int? semester;
  
  List<int> semesterRange(){
    if(semester!=null){
    return List<int>.generate(4, (index) => semester!+index);
    }else{
      return List<int>.generate(10, (index)=> index);
    }
  }

//weight as how preferable is a class with knowledge of hours and everything else to be considered
List<int> calculateWeight(List<List<dynamic>> schedule) {
  var weights = List<int>.filled(schedule.length,0,growable: false);
  for (var subject in schedule){
    int weight = 0;
    var semesters=semesterRange();
    List comparationSubject = [null,null,null,
      subject.length > 3 ? subject[3] : null,
      startPreference,
      endPreference,
      subject.length > 6 ? subject[6] : null,
      startPreference,
      endPreference,
      subject.length > 9 ? subject[9] : null,
      startPreference,
      endPreference
    ];
    if(semesters.contains(subject[0])){
      //int weightMultiplier = 4-(semesters.indexOf(subject[0]));
      int weightMultiplier=1;
      weight+=3*weightMultiplier;
    }
    if(overlappingCheck(subject, comparationSubject)){
      weight+=10;
    }
    weights[schedule.indexOf(subject)]=weight;
  }
  return weights;
}



}

void main() async{
  Weights weights = Weights("11:00", "17:00",null);
    var stopwatch = Stopwatch()..start(); 
  var schedule = await getScheduleV2("ICO","F19");
  var weightsList = weights.calculateWeight(schedule);
    stopwatch.stop();
  for(int i=0;i<schedule.length;i++){
    print("${schedule[i][1]}: ${weightsList[i]}");
  }
    print('executed in ${stopwatch.elapsedMilliseconds} ms');

}

