
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'package:attendance_portal/utils/app_fonts.dart';
import 'package:attendance_portal/utils/images.dart';
import 'package:attendance_portal/providers/common_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// ---------------- DASHBOARD COUNTS (STATIC FOR NOW) ----------------
  static const int totalEmployees = 120;
  static const int presentToday = 92;
  static const int onLeave = 10;
  static const int lateCount = 8;
  static const int visitorsCount = 15;

  /// ---------------- DATE & TIME RANGE STATE ----------------
  DateTime? fromDateTime;
  DateTime? toDateTime;

  String formatDateTimeForDisplay(DateTime dt) {
    final year = dt.year.toString();
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  Future<DateTime?> pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date == null) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  DateTime? parseDateTime(String? dateTimeStr) {
    if (dateTimeStr == null || dateTimeStr.isEmpty) return null;
    try {
      if (dateTimeStr.contains(' ')) {
        return DateTime.parse(dateTimeStr);
      }
      final timeParts = dateTimeStr.split(':');
      final now = DateTime.now();
      return DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(timeParts[0]),
        timeParts.length > 1 ? int.parse(timeParts[1]) : 0,
        timeParts.length > 2 ? int.parse(timeParts[2]) : 0,
      );
    } catch (_) {
      return null;
    }
  }

  bool isWithinRange(AttendanceTableData record) {
    if (fromDateTime == null && toDateTime == null) return true;

    final loginDT = parseDateTime(record.loginTime);
    if (loginDT == null) return false;

    final logoutDT = parseDateTime(record.logoutTime);

    final fromDate = fromDateTime != null
        ? DateTime(fromDateTime!.year, fromDateTime!.month, fromDateTime!.day)
        : null;
    final toDate = toDateTime != null
        ? DateTime(toDateTime!.year, toDateTime!.month, toDateTime!.day)
        : null;

    final recordDate = DateTime(loginDT.year, loginDT.month, loginDT.day);

    if (fromDate != null && recordDate.isBefore(fromDate)) return false;
    if (toDate != null && recordDate.isAfter(toDate)) return false;

    final loginMinutes = loginDT.hour * 60 + loginDT.minute;
    if (fromDateTime != null) {
      final fromMinutes = fromDateTime!.hour * 60 + fromDateTime!.minute;
      if (loginMinutes < fromMinutes) return false;
    }

    if (toDateTime != null) {
      final checkDT = logoutDT ?? loginDT;
      final checkMinutes = checkDT.hour * 60 + checkDT.minute;
      final toMinutes = toDateTime!.hour * 60 + toDateTime!.minute;
      if (checkMinutes > toMinutes) return false;
    }

    return true;
  }

  /// ---------------- API CALL ----------------
  Future<List<AttendanceTableData>> fetchAttendanceHistory() async {
    final commonProvider = Provider.of<CommonProvider>(
      context,
      listen: false,
    );
    await commonProvider.ensureTokenLoaded();
    final token = commonProvider.accessToken;

    if (token.isEmpty) {
      throw Exception('Session expired. Please login again.');
    }

    final response = await http.get(
      Uri.parse('http://172.105.35.217/api/admin/attendance/history'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load attendance data');
    }

    final body = jsonDecode(response.body);
    final List list = body['data']['records'];

    final allRecords = list
        .map((e) => AttendanceTableData.fromJson(e))
        .toList();

    if (fromDateTime == null && toDateTime == null) {
      return allRecords;
    }

    return allRecords.where(isWithinRange).toList();
  }

  void clearFilters() {
    setState(() {
      fromDateTime = null;
      toDateTime = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final verticalController = ScrollController();
    final horizontalController = ScrollController();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ---------------- HEADER ----------------
          Text('Dashboard', style: w600_16Poppins()),
          const SizedBox(height: 4),
          Text(
            'Overview of today’s attendance',
            style: w400_14Poppins(color: Colors.grey),
          ),

          const SizedBox(height: 24),

          /// ---------------- DASHBOARD CARDS ----------------
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 16.0;
              final cardWidth = (constraints.maxWidth - (spacing * 3)) / 4;

              return Row(
                children: [
                  _StatCard(
                    width: cardWidth,
                    title: "Today's Attendance",
                    value: "$presentToday / $totalEmployees",
                    subtitle: "Present / Total",
                  ),
                  const SizedBox(width: spacing),
                  _StatCard(
                    width: cardWidth,
                    title: "Leaves",
                    value: "$onLeave",
                    subtitle: "On Leave",
                  ),
                  const SizedBox(width: spacing),
                  _StatCard(
                    width: cardWidth,
                    title: "Late",
                    value: "$lateCount",
                    subtitle: "Late Check-ins",
                  ),
                  const SizedBox(width: spacing),
                  _StatCard(
                    width: cardWidth,
                    title: "Visitors",
                    value: "$visitorsCount",
                    subtitle: "Checked In",
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 32),

          /// ---------------- FILTERS ----------------
          Text('Filter Attendance', style: w500_16Poppins()),
          const SizedBox(height: 12),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 18, color: Colors.black87),
                label: Text(
                  fromDateTime == null
                      ? 'From Date & Time'
                      : formatDateTimeForDisplay(fromDateTime!),
                  style: w500_14Poppins(color: Colors.black87),
                ),
                onPressed: () async {
                  final dt = await pickDateTime();
                  if (dt != null) setState(() => fromDateTime = dt);
                },
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 18, color: Colors.black87),
                label: Text(
                  toDateTime == null
                      ? 'To Date & Time'
                      : formatDateTimeForDisplay(toDateTime!),
                  style: w500_14Poppins(color: Colors.black87),
                ),
                onPressed: () async {
                  final dt = await pickDateTime();
                  if (dt != null) setState(() => toDateTime = dt);
                },
              ),
              ElevatedButton.icon(
                onPressed: () => setState(() {}),
                icon: const Icon(Icons.filter_alt, size: 18, color: Colors.black87),
                label: Text(
                  'Apply',
                  style: w500_14Poppins(color: Colors.black87),
                ),
              ),
              if (fromDateTime != null || toDateTime != null)
                TextButton.icon(
                  onPressed: clearFilters,
                  icon: const Icon(Icons.clear, size: 18),
                  label: const Text('Clear'),
                ),
            ],
          ),

          const SizedBox(height: 24),

          /// ---------------- TABLE ----------------
          Text('Attendance Details', style: w500_16Poppins()),
          const SizedBox(height: 12),

          SizedBox(
            height: 420,
            child: FutureBuilder<List<AttendanceTableData>>(
              future: fetchAttendanceHistory(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }

                final data = snapshot.data ?? [];

                if (data.isEmpty) {
                  return Center(
                    child: Text(
                      'No attendance records found',
                      style: w400_14Poppins(color: Colors.grey),
                    ),
                  );
                }

                return Scrollbar(
                  controller: verticalController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: verticalController,
                    child: Scrollbar(
                      controller: horizontalController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: horizontalController,
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor: MaterialStateProperty.all(
                            Colors.grey.shade100,
                          ),
                          columns: const [
                            DataColumn(label: Text("ID")),
                            DataColumn(label: Text("Employee Name")),
                            DataColumn(label: Text("Email")),
                            DataColumn(label: Text("Login Time")),
                            DataColumn(label: Text("Logout Time")),
                            DataColumn(label: Text("Status")),
                            DataColumn(label: Text("Working Hours")),
                            DataColumn(label: Text("Login Address")),
                            DataColumn(label: Text("Login Location")),
                            DataColumn(label: Text("Logout Address")),
                            DataColumn(label: Text("Logout Location")),
                          ],
                          rows: data.map((e) {
                            return DataRow(
                              cells: [
                                DataCell(Text(e.id.toString())),
                                DataCell(Text(e.employeeName)),
                                DataCell(Text(e.employeeEmail)),
                                DataCell(Text(e.loginTime)),
                                DataCell(Text(e.logoutTime ?? '-')),
                                DataCell(Text(e.status)),
                                DataCell(Text(e.workingHours ?? '-')),
                                DataCell(Text(e.loginAddress)),
                                DataCell(Text(e.loginLocation)),
                                DataCell(Text(e.logoutAddress ?? '-')),
                                DataCell(Text(e.logoutLocation ?? '-')),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------- STAT CARD ----------------
class _StatCard extends StatelessWidget {
  final double width;
  final String title;
  final String value;
  final String subtitle;

  const _StatCard({
    required this.width,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: w400_14Poppins(color: Colors.grey)),
          const SizedBox(height: 8),
          Text(value, style: w600_16Poppins()),
          const SizedBox(height: 4),
          Text(subtitle, style: w400_13Poppins(color: Colors.grey)),
        ],
      ),
    );
  }
}

/// ---------------- MODEL ----------------
class AttendanceTableData {
  final int id;
  final String employeeName;
  final String employeeEmail;
  final String loginTime;
  final String? logoutTime;
  final String status;
  final String? workingHours;
  final String loginAddress;
  final String loginLocation;
  final String? logoutAddress;
  final String? logoutLocation;

  AttendanceTableData({
    required this.id,
    required this.employeeName,
    required this.employeeEmail,
    required this.loginTime,
    this.logoutTime,
    required this.status,
    this.workingHours,
    required this.loginAddress,
    required this.loginLocation,
    this.logoutAddress,
    this.logoutLocation,
  });

  factory AttendanceTableData.fromJson(Map<String, dynamic> json) {
    return AttendanceTableData(
      id: json['id'] ?? 0,
      employeeName: json['employee_name']?.toString() ?? '',
      employeeEmail: json['employee_email']?.toString() ?? '',
      loginTime: json['login_time']?.toString() ?? '',
      logoutTime: json['logout_time']?.toString(),
      status: json['status']?.toString() ?? '',
      workingHours: json['working_hours']?.toString(),
      loginAddress: json['login_address']?.toString() ?? '',
      loginLocation: json['login_location']?.toString() ?? '',
      logoutAddress: json['logout_address']?.toString(),
      logoutLocation: json['logout_location']?.toString(),
    );
  }
}
