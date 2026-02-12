// import 'dart:convert';

// import 'package:attendance_portal/model/getallemployees.dart';
// import 'package:attendance_portal/providers/common_provider.dart';
// import 'package:attendance_portal/utils/custom_toast.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:provider/provider.dart';

// class GetEmployeeProvider extends ChangeNotifier {
//   static const String baseUrl = 'http://172.105.35.217/api';
//   bool _isLoading = false;
//   bool _disposed = false;

//   bool get isLoading => _isLoading;

//   // ================= SAFE NOTIFY =================
//   void safeNotify() {
//     if (!_disposed) notifyListeners();
//   }

//   void setLoading(bool val) {
//     _isLoading = val;
//     safeNotify();
//   }

//   // ================= EMPLOYEES =================
//   GetAllEmployees? _employeeData;

//   GetAllEmployees? get employeeData => _employeeData;
//   List<Datum> get employeeList => _employeeData?.data ?? [];

//   Future<void> getEmployees(BuildContext context) async {
//     // debugPrint('🔵 getEmployees STARTED - Page: $page');

//     final token = Provider.of<CommonProvider>(
//       context,
//       listen: false,
//     ).accessToken;

//     debugPrint('🔵 Token retrieved: $token'); // Print first 20 chars

//     setLoading(true);

//     try {
//       debugPrint('🔵 Making HTTP request...');

//       final response = await http
//           .get(
//             Uri.parse('$baseUrl/admin/employees'),
//             headers: {
//               'Authorization': 'Bearer $token',
//               'Content-Type': 'application/json',

//               // 'ngrok-skip-browser-warning': 'true', // 🔥 ADD
//               // 'User-Agent': 'PostmanRuntime/7.32.3',
//             },
//           )
//           .timeout(
//             const Duration(seconds: 30),
//             onTimeout: () {
//               throw Exception('Request timeout after 30 seconds');
//             },
//           );

//       debugPrint('🟢 Response received!');
//       debugPrint('📊 STATUS CODE: ${response.statusCode}');
//       debugPrint('📋 HEADERS: ${response.headers}');
//       debugPrint('📄 BODY LENGTH: ${response.body.length} characters');
//       debugPrint(
//         '📝 BODY PREVIEW (first 500 chars): ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}',
//       );

//       if (response.statusCode == 200) {
//         // Check content type
//         final contentType = response.headers['content-type'] ?? '';
//         debugPrint('🔍 Content-Type: $contentType');

//         if (!contentType.contains('application/json')) {
//           debugPrint('❌ NOT JSON - Content type is: $contentType');
//           debugPrint('❌ FULL BODY:\n${response.body}');
//           CustomToast.showErrorToast(
//             msg: 'Server returned HTML instead of JSON',
//           );
//           return;
//         }

//         // Try to parse JSON
//         debugPrint('🔄 Attempting to parse JSON...');
//         try {
//           final jsonData = jsonDecode(response.body);
//           debugPrint('✅ JSON parsed successfully');
//           debugPrint('🔍 JSON keys: ${jsonData.keys}');

//           _employeeData = GetAllEmployees.fromJson(jsonData);
//           debugPrint('✅ Employee data model created');
//           debugPrint('📊 Employee count: ${_employeeData?.count}');
//           debugPrint('📊 Employees in list: ${employeeList.length}');

//           safeNotify();
//           debugPrint('✅ Listeners notified');
//         } catch (e, stack) {
//           debugPrint('❌ JSON PARSING ERROR: $e');
//           debugPrint('📚 PARSE STACK TRACE: $stack');
//           debugPrint('📝 RAW JSON: ${response.body}');
//           CustomToast.showErrorToast(msg: 'Error parsing server data');
//           return;
//         }
//       } else if (response.statusCode == 401) {
//         debugPrint('❌ UNAUTHORIZED - Token may be invalid');
//         CustomToast.showErrorToast(msg: 'Session expired. Please login again.');
//       } else {
//         debugPrint('❌ ERROR STATUS CODE: ${response.statusCode}');
//         debugPrint('❌ ERROR BODY: ${response.body}');
//         CustomToast.showErrorToast(msg: 'Server error: ${response.statusCode}');
//       }
//     } on http.ClientException catch (e, stack) {
//       debugPrint('❌ HTTP CLIENT EXCEPTION: $e');
//       debugPrint('📚 STACK TRACE: $stack');
//       CustomToast.showErrorToast(msg: 'Network connection failed');
//     } on FormatException catch (e, stack) {
//       debugPrint('❌ FORMAT EXCEPTION (likely JSON parse): $e');
//       debugPrint('📚 STACK TRACE: $stack');
//       CustomToast.showErrorToast(msg: 'Invalid data format from server');
//     } catch (e, stack) {
//       debugPrint('❌ GENERAL EXCEPTION: $e');
//       debugPrint('❌ EXCEPTION TYPE: ${e.runtimeType}');
//       debugPrint('📚 FULL STACK TRACE: $stack');
//       CustomToast.showErrorToast(msg: 'Unexpected error: ${e.toString()}');
//     } finally {
//       debugPrint('🔵 Finally block - Setting loading to false');
//       setLoading(false);
//       debugPrint('🏁 getEmployees COMPLETED');
//     }
//   }

//   @override
//   void dispose() {
//     _disposed = true;
//     super.dispose();
//   }
// }

import 'dart:convert';
import 'package:attendance_portal/model/getallemployees.dart';
import 'package:attendance_portal/providers/common_provider.dart';
import 'package:attendance_portal/utils/custom_toast.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

class GetEmployeeProvider extends ChangeNotifier {
  static const String baseUrl = 'http://172.105.35.217/api';

  bool _isLoading = false;
  bool _disposed = false;

  bool get isLoading => _isLoading;

  // ================= SAFE NOTIFY =================
  void safeNotify() {
    if (!_disposed) notifyListeners();
  }

  void setLoading(bool val) {
    _isLoading = val;
    safeNotify();
  }

  // ================= EMPLOYEES =================
  GetAllEmployees? _employeeData;

  GetAllEmployees? get employeeData => _employeeData;
  List<Datum> get employeeList => _employeeData?.data ?? [];

  // ================= GET EMPLOYEES =================
  Future<void> getEmployees(BuildContext context) async {
    final commonProvider = Provider.of<CommonProvider>(
      context,
      listen: false,
    );
    await commonProvider.ensureTokenLoaded();
    final token = commonProvider.accessToken;

    if (token.isEmpty) {
      CustomToast.showErrorToast(msg: 'Session expired. Please login again.');
      return;
    }

    setLoading(true);

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/employees'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        _employeeData = GetAllEmployees.fromJson(jsonData);
        safeNotify();
      } else if (response.statusCode == 401) {
        CustomToast.showErrorToast(msg: 'Session expired. Please login again.');
      } else {
        CustomToast.showErrorToast(msg: 'Failed to load employees');
      }
    } catch (e) {
      CustomToast.showErrorToast(msg: 'Network error');
    } finally {
      setLoading(false);
    }
  }

  // ================= UPDATE EMPLOYEE =================
  Future<void> updateEmployee(
    BuildContext context,
    String empCode,
    String name,
    String phone,
    String email,
  ) async {
    final token = Provider.of<CommonProvider>(
      context,
      listen: false,
    ).accessToken;

    setLoading(true);

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/admin/employees/$empCode'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "emp_full_name": name,
          "emp_contact": phone,
          "emp_email": email,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        CustomToast.showSuccessToast(msg: 'Employee updated successfully');

        // 🔄 Refresh table
        await getEmployees(context);
      } else {
        CustomToast.showErrorToast(msg: 'Failed to update employee');
      }
    } catch (e) {
      CustomToast.showErrorToast(msg: 'Update error');
    } finally {
      setLoading(false);
    }
  }

  // ================= DELETE EMPLOYEE =================
  Future<void> deleteEmployee(BuildContext context, String empCode) async {
    final token = Provider.of<CommonProvider>(
      context,
      listen: false,
    ).accessToken;

    setLoading(true);

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/admin/employees/$empCode'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        CustomToast.showSuccessToast(msg: 'Employee deleted successfully');

        // 🔄 Refresh table
        await getEmployees(context);
      } else {
        CustomToast.showErrorToast(msg: 'Failed to delete employee');
      }
    } catch (e) {
      CustomToast.showErrorToast(msg: 'Delete error');
    } finally {
      setLoading(false);
    }
  }

  // ================= DISPOSE =================
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
