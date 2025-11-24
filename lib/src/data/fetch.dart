import 'package:http/http.dart' as http;
import 'dart:convert';

/// A class to fetch subject-related data from a local server (soon to be set url from actual service).
/// It uses a persistent HTTP client for efficiency.

//Fetch data of an specific subject, teachers, schedules, etc.
class SubjectData {
  final http.Client client;
  static const String _host = 'localhost:8008'; // Use HTTP for local server

  // Reuse a persistent HTTP client instance
  SubjectData({http.Client? client}) : client = client ?? http.Client();

  Uri _build(String path) => Uri.http(_host, path); // HTTP instead of HTTPS

  Future<dynamic> subjectsByCareer(String id) async {
    try {
      final response = await client.get(_build("/materia/carrera/$id"));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<dynamic> teachersByRFC(String rfc) async {
    try {
      final response = await client.get(_build("/profesor/rfc/$rfc"));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<dynamic> scheduleByKeySubject(String clave) async {
    try {
      final response =
          await client.get(_build("/horario/materia/clave/$clave"));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  void dispose() {
    client.close();
  }
}
