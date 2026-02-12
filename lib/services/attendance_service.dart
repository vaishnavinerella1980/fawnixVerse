import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/attendance_history.dart';

class AttendanceService {
  static const String baseUrl = 'http://172.105.35.217/api';

  static Future<List<AttendanceHistory>> fetchAttendance() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/attendance/history'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final List records = decoded['data']['records'];

      return records.map((e) => AttendanceHistory.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch attendance');
    }
  }
}
