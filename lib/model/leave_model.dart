// class LeaveModel {
//   final int id;
//   final String empCode;
//   final String dayType;
//   final String leaves;

//   LeaveModel({
//     required this.id,
//     required this.empCode,
//     required this.dayType,
//     required this.leaves,
//   });

//   factory LeaveModel.fromJson(Map<String, dynamic> json) {
//     return LeaveModel(
//       id: json['id'],
//       empCode: json['emp_code'],
//       dayType: json['day_type'],
//       leaves: json['leaves'].toString(),
//     );
//   }
// }

class LeaveModel {
  final int id;
  final String empCode;
  final String empName;
  final String empFullName;
  final String empEmail;
  final String empDesignation;
  final String empManager;
  final String managerCode;
  final String managerEmail;
  final String leaveType;
  final String fromDate;
  final String toDate;
  final String duration;
  final String leaveCount;
  final String status;
  final String? notes;
  final String? remarks;
  final String? appliedAt;
  final String? createdAt;
  final String? updatedAt;
  final String? reviewedAt;
  final String? reviewedBy;

  LeaveModel({
    required this.id,
    required this.empCode,
    required this.empName,
    required this.empFullName,
    required this.empEmail,
    required this.empDesignation,
    required this.empManager,
    required this.managerCode,
    required this.managerEmail,
    required this.leaveType,
    required this.fromDate,
    required this.toDate,
    required this.duration,
    required this.leaveCount,
    required this.status,
    this.notes,
    this.remarks,
    this.appliedAt,
    this.createdAt,
    this.updatedAt,
    this.reviewedAt,
    this.reviewedBy,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> json) {
    return LeaveModel(
      id: json['id'] ?? 0,
      empCode: json['emp_code'] ?? '',
      empName: json['emp_name'] ?? '',
      empFullName: json['emp_full_name'] ?? '',
      empEmail: json['emp_email'] ?? '',
      empDesignation: json['emp_designation'] ?? '',
      empManager: json['emp_manager'] ?? '',
      managerCode: json['manager_code'] ?? '',
      managerEmail: json['manager_email'] ?? '',
      leaveType: json['leave_type'] ?? '',
      fromDate: json['from_date'] ?? '',
      toDate: json['to_date'] ?? '',
      duration: json['duration'] ?? '',
      leaveCount: json['leave_count'] ?? '',
      status: json['status'] ?? '',
      notes: json['notes'],
      remarks: json['remarks'],
      appliedAt: json['applied_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      reviewedAt: json['reviewed_at'],
      reviewedBy: json['reviewed_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'emp_code': empCode,
      'emp_name': empName,
      'emp_full_name': empFullName,
      'emp_email': empEmail,
      'emp_designation': empDesignation,
      'emp_manager': empManager,
      'manager_code': managerCode,
      'manager_email': managerEmail,
      'leave_type': leaveType,
      'from_date': fromDate,
      'to_date': toDate,
      'duration': duration,
      'leave_count': leaveCount,
      'status': status,
      'notes': notes,
      'remarks': remarks,
      'applied_at': appliedAt,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'reviewed_at': reviewedAt,
      'reviewed_by': reviewedBy,
    };
  }
}
