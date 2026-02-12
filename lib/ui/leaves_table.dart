// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class LeavesTable extends StatefulWidget {
//   const LeavesTable({super.key});

//   @override
//   State<LeavesTable> createState() => _LeavesTableState();
// }

// class _LeavesTableState extends State<LeavesTable> {
//   bool isLoading = false;
//   String? errorMessage;

//   List<dynamic> leaves = [];
//   List<dynamic> filteredLeaves = [];

//   // Scroll controllers
//   final ScrollController _verticalController = ScrollController();
//   final ScrollController _horizontalController = ScrollController();

//   // Filters
//   final TextEditingController _nameController = TextEditingController();
//   DateTime? fromDate;
//   DateTime? toDate;

//   // Base API config
//   final String baseUrl = "http://172.105.35.217/api";
//   final String leavesEndpoint = "/admin/leaves";

//   @override
//   void initState() {
//     super.initState();
//     fetchLeaves();
//   }

//   @override
//   void dispose() {
//     _verticalController.dispose();
//     _horizontalController.dispose();
//     _nameController.dispose();
//     super.dispose();
//   }

//   /// 🔐 Get token
//   Future<String?> _getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     String? token =
//         prefs.getString("token") ??
//         prefs.getString("access_token") ??
//         prefs.getString("jwt") ??
//         prefs.getString("auth_token");
//     return token;
//   }

//   Future<void> fetchLeaves() async {
//     setState(() {
//       isLoading = true;
//       errorMessage = null;
//     });

//     try {
//       final token = await _getToken();
//       if (token == null || token.isEmpty) {
//         throw Exception("No auth token found. Please login again.");
//       }

//       final url = Uri.parse(baseUrl + leavesEndpoint);

//       final response = await http.get(
//         url,
//         headers: {
//           "Content-Type": "application/json",
//           "Authorization": "Bearer $token",
//         },
//       );

//       if (response.statusCode == 200) {
//         final decoded = json.decode(response.body);

//         if (decoded["success"] == true) {
//           setState(() {
//             leaves = decoded["data"]["leaves"] ?? [];
//             filteredLeaves = List.from(leaves);
//           });
//         } else {
//           setState(() {
//             errorMessage = "API returned success=false";
//           });
//         }
//       } else {
//         setState(() {
//           errorMessage = "Server error: ${response.statusCode}";
//         });
//       }
//     } catch (e) {
//       setState(() {
//         errorMessage = "Error fetching leaves: $e";
//       });
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }

//   /// 🧠 Apply filters
//   void applyFilters() {
//     setState(() {
//       filteredLeaves = leaves.where((leave) {
//         final name = (leave["emp_name"] ?? "").toString().toLowerCase();
//         final query = _nameController.text.toLowerCase();

//         bool matchesName = query.isEmpty || name.contains(query);

//         bool matchesDate = true;
//         if (fromDate != null || toDate != null) {
//           DateTime? leaveFrom;
//           try {
//             leaveFrom = DateTime.parse(leave["from_date"]);
//           } catch (_) {}

//           if (leaveFrom != null) {
//             if (fromDate != null && leaveFrom.isBefore(fromDate!)) {
//               matchesDate = false;
//             }
//             if (toDate != null && leaveFrom.isAfter(toDate!)) {
//               matchesDate = false;
//             }
//           }
//         }

//         return matchesName && matchesDate;
//       }).toList();
//     });
//   }

//   String formatDate(String? dateStr) {
//     if (dateStr == null || dateStr.isEmpty) return "-";
//     try {
//       final dt = DateTime.parse(dateStr);
//       return DateFormat("dd-MM-yyyy").format(dt);
//     } catch (_) {
//       return dateStr;
//     }
//   }

//   Future<void> pickFromDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: fromDate ?? DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null) {
//       setState(() => fromDate = picked);
//       applyFilters();
//     }
//   }

//   Future<void> pickToDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: toDate ?? DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null) {
//       setState(() => toDate = picked);
//       applyFilters();
//     }
//   }

//   Widget _buildFilters() {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Wrap(
//         spacing: 12,
//         runSpacing: 12,
//         crossAxisAlignment: WrapCrossAlignment.center,
//         children: [
//           SizedBox(
//             width: 250,
//             child: TextField(
//               controller: _nameController,
//               decoration: const InputDecoration(
//                 labelText: "Search by Employee Name",
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.search),
//               ),
//               onChanged: (_) => applyFilters(),
//             ),
//           ),
//           ElevatedButton.icon(
//             onPressed: pickFromDate,
//             icon: const Icon(Icons.date_range),
//             label: Text(
//               fromDate == null
//                   ? "From Date"
//                   : DateFormat("dd-MM-yyyy").format(fromDate!),
//             ),
//           ),
//           ElevatedButton.icon(
//             onPressed: pickToDate,
//             icon: const Icon(Icons.date_range),
//             label: Text(
//               toDate == null
//                   ? "To Date"
//                   : DateFormat("dd-MM-yyyy").format(toDate!),
//             ),
//           ),
//           TextButton(
//             onPressed: () {
//               setState(() {
//                 _nameController.clear();
//                 fromDate = null;
//                 toDate = null;
//                 filteredLeaves = List.from(leaves);
//               });
//             },
//             child: const Text("Clear Filters"),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTable() {
//     return Scrollbar(
//       controller: _verticalController,
//       thumbVisibility: true,
//       child: SingleChildScrollView(
//         controller: _verticalController,
//         scrollDirection: Axis.vertical,
//         child: Scrollbar(
//           controller: _horizontalController,
//           thumbVisibility: true,
//           notificationPredicate: (notification) => notification.depth == 1,
//           child: SingleChildScrollView(
//             controller: _horizontalController,
//             scrollDirection: Axis.horizontal,
//             child: DataTable(
//               columns: const [
//                 DataColumn(label: Text("ID")),
//                 DataColumn(label: Text("Employee")),
//                 DataColumn(label: Text("Code")),
//                 DataColumn(label: Text("Email")),
//                 DataColumn(label: Text("Type")),
//                 DataColumn(label: Text("From")),
//                 DataColumn(label: Text("To")),
//                 DataColumn(label: Text("Duration")),
//                 DataColumn(label: Text("Count")),
//                 DataColumn(label: Text("Status")),
//               ],
//               rows: filteredLeaves.map<DataRow>((leave) {
//                 return DataRow(
//                   cells: [
//                     DataCell(Text(leave["id"]?.toString() ?? "-")),
//                     DataCell(Text(leave["emp_name"] ?? "-")),
//                     DataCell(Text(leave["emp_code"] ?? "-")),
//                     DataCell(Text(leave["emp_email"] ?? "-")),
//                     DataCell(Text(leave["leave_type"] ?? "-")),
//                     DataCell(Text(formatDate(leave["from_date"]))),
//                     DataCell(Text(formatDate(leave["to_date"]))),
//                     DataCell(Text(leave["duration"]?.toString() ?? "-")),
//                     DataCell(Text(leave["leave_count"]?.toString() ?? "-")),
//                     DataCell(Text(leave["status"] ?? "-")),
//                   ],
//                 );
//               }).toList(),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Admin Leaves"),
//         actions: [
//           IconButton(icon: const Icon(Icons.refresh), onPressed: fetchLeaves),
//         ],
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : errorMessage != null
//           ? Center(child: Text(errorMessage!))
//           : Column(
//               children: [
//                 _buildFilters(),
//                 Expanded(
//                   child: filteredLeaves.isEmpty
//                       ? const Center(child: Text("No leaves found"))
//                       : Padding(
//                           padding: const EdgeInsets.all(8.0),
//                           child: _buildTable(),
//                         ),
//                 ),
//               ],
//             ),
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:attendance_portal/utils/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LeavesTable extends StatefulWidget {
  const LeavesTable({super.key});

  @override
  State<LeavesTable> createState() => _LeavesTableState();
}

class _LeavesTableState extends State<LeavesTable> {
  bool isLoading = false;
  String? errorMessage;

  List<dynamic> leaves = [];
  List<dynamic> filteredLeaves = [];

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  final TextEditingController _nameController = TextEditingController();
  DateTime? fromDate;
  DateTime? toDate;

  final String baseUrl = "http://172.105.35.217/api";
  final String leavesEndpoint = "/admin/leaves";

  @override
  void initState() {
    super.initState();
    fetchLeaves();
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token") ??
        prefs.getString("access_token") ??
        prefs.getString("jwt") ??
        prefs.getString("auth_token");
  }

  Future<void> fetchLeaves() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        throw Exception("No auth token found. Please login again.");
      }

      final url = Uri.parse(baseUrl + leavesEndpoint);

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
          setState(() {
            leaves = decoded["data"]["leaves"] ?? [];
            filteredLeaves = List.from(leaves);
          });
        } else {
          setState(() => errorMessage = "API returned success=false");
        }
      } else {
        setState(() => errorMessage = "Server error: ${response.statusCode}");
      }
    } catch (e) {
      setState(() => errorMessage = "Error fetching leaves: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void applyFilters() {
    setState(() {
      filteredLeaves = leaves.where((leave) {
        final name = (leave["emp_name"] ?? "").toString().toLowerCase();
        final query = _nameController.text.toLowerCase();

        bool matchesName = query.isEmpty || name.contains(query);

        bool matchesDate = true;
        if (fromDate != null || toDate != null) {
          DateTime? leaveFrom;
          try {
            leaveFrom = DateTime.parse(leave["from_date"]);
          } catch (_) {}

          if (leaveFrom != null) {
            if (fromDate != null && leaveFrom.isBefore(fromDate!)) {
              matchesDate = false;
            }
            if (toDate != null && leaveFrom.isAfter(toDate!)) {
              matchesDate = false;
            }
          }
        }

        return matchesName && matchesDate;
      }).toList();
    });
  }

  String formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "-";
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat("dd-MM-yyyy").format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  Future<void> pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fromDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => fromDate = picked);
      applyFilters();
    }
  }

  Future<void> pickToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: toDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => toDate = picked);
      applyFilters();
    }
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 250,
            child: TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Search by Employee Name",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => applyFilters(),
            ),
          ),
          ElevatedButton.icon(
            onPressed: pickFromDate,
            icon: const Icon(Icons.date_range),
            label: Text(
              fromDate == null
                  ? "From Date"
                  : DateFormat("dd-MM-yyyy").format(fromDate!),
            ),
          ),
          ElevatedButton.icon(
            onPressed: pickToDate,
            icon: const Icon(Icons.date_range),
            label: Text(
              toDate == null
                  ? "To Date"
                  : DateFormat("dd-MM-yyyy").format(toDate!),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _nameController.clear();
                fromDate = null;
                toDate = null;
                filteredLeaves = List.from(leaves);
              });
            },
            child: const Text("Clear Filters"),
          ),
        ],
      ),
    );
  }

  Widget _buildTable() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          color: const Color(0xFFF5F6FA),
          child: Scrollbar(
            controller: _verticalController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _verticalController,
              child: Scrollbar(
                controller: _horizontalController,
                thumbVisibility: true,
                notificationPredicate: (n) => n.depth == 1,
                child: SingleChildScrollView(
                  controller: _horizontalController,
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      headingRowColor: MaterialStateProperty.all(
                        const Color(0xFFF2F2F5),
                      ),
                      dataRowColor: MaterialStateProperty.all(Colors.white),
                      columnSpacing: 24,
                      headingTextStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      columns: const [
                        DataColumn(label: Text("ID")),
                        DataColumn(label: Text("Employee")),
                        DataColumn(label: Text("Code")),
                        DataColumn(label: Text("Email")),
                        DataColumn(label: Text("Type")),
                        DataColumn(label: Text("From")),
                        DataColumn(label: Text("To")),
                        DataColumn(label: Text("Duration")),
                        DataColumn(label: Text("Count")),
                        DataColumn(label: Text("Status")),
                      ],
                      rows: filteredLeaves.map<DataRow>((leave) {
                        return DataRow(
                          cells: [
                            DataCell(Text(leave["id"]?.toString() ?? "-")),
                            DataCell(Text(leave["emp_name"] ?? "-")),
                            DataCell(Text(leave["emp_code"] ?? "-")),
                            DataCell(Text(leave["emp_email"] ?? "-")),
                            DataCell(Text(leave["leave_type"] ?? "-")),
                            DataCell(Text(formatDate(leave["from_date"]))),
                            DataCell(Text(formatDate(leave["to_date"]))),
                            DataCell(
                              Text(leave["duration"]?.toString() ?? "-"),
                            ),
                            DataCell(
                              Text(leave["leave_count"]?.toString() ?? "-"),
                            ),
                            DataCell(Text(leave["status"] ?? "-")),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.appBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text("Leaves Management"),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: fetchLeaves),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(child: Text(errorMessage!))
          : Column(
              children: [
                _buildFilters(),
                Expanded(
                  child: filteredLeaves.isEmpty
                      ? const Center(child: Text("No leaves found"))
                      : SizedBox.expand(child: _buildTable()),
                ),
              ],
            ),
    );
  }
}
