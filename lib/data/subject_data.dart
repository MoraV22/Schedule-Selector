// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;

class SubjectData {
  final http.Client client;

  // Reuse a persistent HTTP client instance
  SubjectData({http.Client? client}) : client = client ?? http.Client();

  Future<dynamic> subjectsByCareer(String career) async {
    final urlKernel = Uri.https("mex-ico.mx", "/kernel/public/api/materias/licenciatura/$career/plan-estudios/F19");
    final response = await client.get(urlKernel);
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      print("Failed in subjectsByCareer https request");
      print(career);
      return null;
    }
  }

  Future<dynamic> teachersByRFC(String rfc) async {
    final urlKernel = Uri.https("mex-ico.mx", "/kernel/public/api/docentes/rfc/$rfc");
    final response = await client.get(urlKernel);
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      print("Failed in teachersByRFC https request");
      print(rfc);
      return null;
    }
  }

  Future<dynamic> scheduleByKeySubject(String key) async {
    final urlCronos = Uri.https("mex-ico.mx", "/cronos/public/api/horarios/clave-materia/$key");
    final response = await client.get(urlCronos);
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      print("Failed in scheduleByKeySubject https request");
      print(key);
      return null;
    }
  }
}
void main () async{
  var subjectData = SubjectData();
  var careerSubjects = await subjectData.subjectsByCareer("ICO");
  careerSubjects = careerSubjects['data'];
  for (var subject in careerSubjects) {
    print(subject);
  }   
}