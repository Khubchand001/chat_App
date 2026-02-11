import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.29.118.72:8000/chat";

  static Future<String> sendText(String message) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "type": "text",
        "message": message,
      }),
    );

    final data = jsonDecode(response.body);
    return data["reply"];
  }

  static Future<String> sendImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "type": "image",
        "image": base64Image,
      }),
    );

    final data = jsonDecode(response.body);
    return data["reply"];
  }
}
