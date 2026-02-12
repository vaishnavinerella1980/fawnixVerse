// class AttendanceHistory {
//   final int id;
//   final String employeeName;
//   final String employeeEmail;
//   final String loginTime;
//   final String? logoutTime;
//   final String status;
//   final String? workingHours;
//   final String loginAddress;

//   AttendanceHistory({
//     required this.id,
//     required this.employeeName,
//     required this.employeeEmail,
//     required this.loginTime,
//     this.logoutTime,
//     required this.status,
//     this.workingHours,
//     required this.loginAddress,
//   });

//   factory AttendanceHistory.fromJson(Map<String, dynamic> json) {
//     return AttendanceHistory(
//       id: json['id'],
//       employeeName: json['employee_name'] ?? '',
//       employeeEmail: json['employee_email'] ?? '',
//       loginTime: json['login_time'] ?? '',
//       logoutTime: json['logout_time'],
//       status: json['status'] ?? '',
//       workingHours: json['working_hours'],
//       loginAddress: json['login_address'] ?? '',
//     );
//   }
// }

class AttendanceHistory {
  final int id;
  final String employeeName;
  final String employeeEmail;
  // final String date;
  final String loginTime;
  final String? logoutTime;
  final String status;
  final String? workingHours;
  final String loginAddress;
  final String loginLocation;
  final String? logoutAddress;
  final String? logoutLocation;

  AttendanceHistory({
    required this.id,
    required this.employeeName,
    required this.employeeEmail,
    // required this.date,
    required this.loginTime,
    this.logoutTime,
    required this.status,
    this.workingHours,
    required this.loginAddress,
    required this.loginLocation,
    this.logoutAddress,
    this.logoutLocation,
  });

  factory AttendanceHistory.fromJson(Map<String, dynamic> json) {
    return AttendanceHistory(
      id: json['id'] as int,
      employeeName: json['employee_name'] ?? '',
      employeeEmail: json['employee_email'] ?? '',
      // date: json['date'] ?? '',
      loginTime: json['login_time'] ?? '',
      logoutTime: json['logout_time'], // nullable
      status: json['status'] ?? '',
      workingHours: json['working_hours']
          ?.toString(), // null / string / number safe
      loginAddress: json['login_address'] ?? '',
      loginLocation: json['login_location'] ?? '',
      logoutAddress: json['logout_address'],
      logoutLocation: json['logout_location'],
    );
  }
}
