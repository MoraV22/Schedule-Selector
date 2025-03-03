// ignore_for_file: avoid_print 

import 'package:intl/intl.dart';
// ignore: unused_import
import 'scrapping.dart';


//puctuation of teachers ICO 01/01/2025 of fourth, fifth and sixth
Map<String, int> teacherRatings = {
  'Boyer': 180,
  'Pedro': 120,
  'Quintana': 170,
  'Mondragon': 150,
  'Silvia':120,
  'Ernesto':130,
  'Salas':160,
  'Arzaluz':180,
  'Ledezma':200,
  'Elfego':110,
  'Karina':90,
  'Beatriz':150,
  'Guadalupe':100,
  'Samuel':100,
  'Torres':140,
  'Araceli':90,
  'Jesus':120,
  'Marcelo':150,
  'Trejo':100,
  'Angeles':30,
  'Mariano':150
};

//weight as how preferable is a class with knowledge of hours and everything else to be considered
Map<int,List<dynamic>> calculateWeight(List<List<dynamic>> schedule) {
  var weights = List<int>.filled(schedule.length,0,growable: false);
  for(var subject in schedule){
  int index=schedule.indexOf(subject);
  String teacher = subject[2];  // Assuming the teacher is in the second index
  for (String key in teacherRatings.keys){
      if(teacher.contains(key.toUpperCase())){
        weights[index]+=teacherRatings[key]!;
        break;
      }
  }
DateFormat format = DateFormat("HH:mm");

DateTime start1 = format.parse(subject[4]);
DateTime end1 = format.parse(subject[5]);

// Handle potential null values and out-of-bounds indexes for the second set of times
DateTime start2 =  start1;
DateTime end2 = end1;
if(subject.length>7){
  DateTime start2=format.parse(subject[8]);
  DateTime end2=format.parse(subject[9]);

}


// Check the class time (e.g., prefer classes earlier in the day)
if (start1.isAfter(format.parse("08:59")) && end1.isBefore(format.parse("15:01")) &&
start2.isAfter(format.parse("08:59")) && end2.isBefore(format.parse("15:01"))) {
  weights[index] += 100;
}


if(subject[0]=="4"){
      weights[index]+=100;
}else if(subject[0]=="5"){
      weights[index]+=50;
}

String mode=subject[6];
if(mode.contains("MEDIACION") || mode.contains("PARALELO") ){
    weights[index]-=70;
}

if(subject.length>7){
  mode=subject[10];
  if(mode.contains("MEDIACION") || mode.contains("PARALELO") ){
    weights[index]-=70;
}
}

  }
Map<int,List<dynamic>> relations = Map.fromIterables(weights,schedule);
  return relations;
}

void main(){
  var schedule=getSchedule();
  var weights= calculateWeight(schedule);
  for(var subject in schedule){
    print(subject);
    print(weights[schedule.indexOf(subject)]);
    print("");
  }
}

