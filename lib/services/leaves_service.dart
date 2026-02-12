import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_constants.dart';

class LeavesService {
  static Future<List<dynamic>> fetchAdminLeaves(String token) async {
    final url = Uri.parse(ApiConstants.baseUrl + ApiConstants.adminLeaves);

    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);

      if (decoded["success"] == true) {
        return decoded["data"]["leaves"] ?? [];
      } else {
        throw Exception("API returned success=false");
      }
    } else {
      throw Exception("Failed to load leaves: ${response.statusCode}");
    }
  }
}
