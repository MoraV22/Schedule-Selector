import "package:http/http.dart" as http;

class KernelData {
  static Future<void> get() async {
    final url =
        Uri.https("mex-ico.mx", "/kernel/public/api/alumnos/cuenta/1912921");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        // Handle successful response
        print("Data fetched successfully: ${response.body}");
      } else {
        // Handle error response
        print("Error fetching data: ${response.statusCode}");
      }
    } catch (e) {
      // Handle any exceptions
      print("Exception occurred: $e");
    }
  }
}

void main() async {
  await KernelData.get();
}
