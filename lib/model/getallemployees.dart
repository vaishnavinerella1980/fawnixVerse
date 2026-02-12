// To parse this JSON data, do
//
//     final getAllEmployees = getAllEmployeesFromJson(jsonString);

import 'dart:convert';

GetAllEmployees getAllEmployeesFromJson(String str) =>
    GetAllEmployees.fromJson(json.decode(str));

String getAllEmployeesToJson(GetAllEmployees data) =>
    json.encode(data.toJson());

class GetAllEmployees {
  final int count;
  final List<Datum> data;
  final bool success;
  // final Pagination? pagination;

  GetAllEmployees({
    required this.count,
    required this.data,
    required this.success,
    // this.pagination,
  });

  factory GetAllEmployees.fromJson(Map<String, dynamic> json) {
    return GetAllEmployees(
      count: json['count'] ?? 0,
      success: json['success'] ?? false,
      data: (json['data'] as List? ?? [])
          .map((e) => Datum.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      // pagination: json['pagination'] == null
      //     ? null
      //     : Pagination.fromJson(Map<String, dynamic>.from(json['pagination'])),
    );
  }

  Map<String, dynamic> toJson() => {
    "count": count,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "success": success,
    // "pagination": pagination?.toJson(),
  };
}

class Datum {
  dynamic empBranchId;
  String empCode;
  String? empContact;
  String? empDesignation;
  String? empEmail;
  String empFullName;
  dynamic empInformingManager;
  String? empManager;
  bool? isActive;
  DateTime? lastLogin;
  String? role;

  Datum({
    required this.empBranchId,
    required this.empCode,
    required this.empContact,
    required this.empDesignation,
    required this.empEmail,
    required this.empFullName,
    required this.empInformingManager,
    required this.empManager,
    required this.isActive,
    required this.lastLogin,
    required this.role,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    empBranchId: json["emp_branch_id"],
    empCode: json["emp_code"],
    empContact: json["emp_contact"],
    empDesignation: json["emp_designation"],
    empEmail: json["emp_email"],
    empFullName: json["emp_full_name"],
    empInformingManager: json["emp_informing_manager"],
    empManager: json["emp_manager"],
    isActive: json["is_active"],
    lastLogin: json["last_login"] == null
        ? null
        : DateTime.parse(json["last_login"]),
    role: json["role"],
  );

  Map<String, dynamic> toJson() => {
    "emp_branch_id": empBranchId,
    "emp_code": empCode,
    "emp_contact": empContact,
    "emp_designation": empDesignation,
    "emp_email": empEmail,
    "emp_full_name": empFullName,
    "emp_informing_manager": empInformingManager,
    "emp_manager": empManager,
    "is_active": isActive,
    "last_login": lastLogin?.toIso8601String(),
    "role": role,
  };
}

// class Pagination {
//   int currentPage;
//   int totalPages;
//   int totalItems;
//   int itemsPerPage;
//   bool hasNextPage;
//   bool hasPrevPage;
//   dynamic nextPage;
//   dynamic prevPage;

//   Pagination({
//     required this.currentPage,
//     required this.totalPages,
//     required this.totalItems,
//     required this.itemsPerPage,
//     required this.hasNextPage,
//     required this.hasPrevPage,
//     required this.nextPage,
//     required this.prevPage,
//   });

//   factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
//     currentPage: json["currentPage"] ?? 1,
//     totalPages: json["totalPages"] ?? 1,
//     totalItems: json["totalItems"] ?? 0,
//     itemsPerPage: json["itemsPerPage"] ?? 20,
//     hasNextPage: json["hasNextPage"] ?? false,
//     hasPrevPage: json["hasPrevPage"] ?? false,
//     nextPage: json["nextPage"],
//     prevPage: json["prevPage"],
//   );

//   Map<String, dynamic> toJson() => {
//     "currentPage": currentPage,
//     "totalPages": totalPages,
//     "totalItems": totalItems,
//     "itemsPerPage": itemsPerPage,
//     "hasNextPage": hasNextPage,
//     "hasPrevPage": hasPrevPage,
//     "nextPage": nextPage,
//     "prevPage": prevPage,
//   };
// }
