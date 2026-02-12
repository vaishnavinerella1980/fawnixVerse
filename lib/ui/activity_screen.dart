// import 'dart:convert';
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class ActivityScreen extends StatefulWidget {
//   const ActivityScreen({super.key});

//   @override
//   State<ActivityScreen> createState() => _ActivityScreenState();
// }

// class _ActivityScreenState extends State<ActivityScreen> {
//   bool isLoading = false;
//   String? errorMessage;

//   List<dynamic> activities = []; // original
//   List<dynamic> filteredActivities = []; // filtered

//   // Scroll controllers for scrollbars
//   final ScrollController _verticalController = ScrollController();
//   final ScrollController _horizontalController = ScrollController();

//   // Base API config
//   final String baseUrl = "http://172.105.35.217/api";
//   final String activitiesEndpoint = "/admin/activities";

//   // Filters
//   int limit = 100;
//   String? type; // field_visit, branch_visit, meal_break
//   bool includeTracking = true;
//   bool includeActivityTracking = true;

//   @override
//   void initState() {
//     super.initState();
//     fetchActivities();
//   }

//   @override
//   void dispose() {
//     _verticalController.dispose();
//     _horizontalController.dispose();
//     super.dispose();
//   }

//   /// 🔐 Get token
//   Future<String?> _getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString("token") ??
//         prefs.getString("access_token") ??
//         prefs.getString("jwt") ??
//         prefs.getString("auth_token");
//   }

//   Uri _buildUri() {
//     final params = <String, String>{
//       "limit": limit.toString(),
//       "include_tracking": includeTracking.toString(),
//       "include_activity_tracking": includeActivityTracking.toString(),
//     };

//     return Uri.parse(
//       baseUrl + activitiesEndpoint,
//     ).replace(queryParameters: params);
//   }

//   Future<void> fetchActivities() async {
//     setState(() {
//       isLoading = true;
//       errorMessage = null;
//     });

//     try {
//       final token = await _getToken();
//       if (token == null || token.isEmpty) {
//         throw Exception("No auth token found. Please login again.");
//       }

//       final url = _buildUri();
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
//           final List<dynamic> data = decoded["data"]["activities"] ?? [];
//           setState(() {
//             activities = data;
//             _applyFilters(); // apply filter after fetch
//           });
//         } else {
//           setState(() => errorMessage = "API returned success=false");
//         }
//       } else {
//         setState(() => errorMessage = "Server error: ${response.statusCode}");
//       }
//     } catch (e) {
//       setState(() => errorMessage = "Error fetching activities: $e");
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }

//   /// ✅ Apply filters locally
//   void _applyFilters() {
//     List<dynamic> temp = List.from(activities);

//     if (type != null && type!.isNotEmpty) {
//       temp = temp.where((a) => a["activity_type"] == type).toList();
//     }

//     setState(() {
//       filteredActivities = temp;
//     });
//   }

//   String _fmt(String? dt) {
//     if (dt == null || dt.isEmpty) return "-";
//     try {
//       final d = DateTime.parse(dt.replaceFirst(' ', 'T'));
//       return DateFormat("dd-MM-yyyy HH:mm").format(d);
//     } catch (_) {
//       return dt;
//     }
//   }

//   Widget _buildFilters() {
//     return Padding(
//       padding: const EdgeInsets.all(12.0),
//       child: Wrap(
//         spacing: 12,
//         runSpacing: 8,
//         crossAxisAlignment: WrapCrossAlignment.center,
//         children: [
//           SizedBox(
//             width: 180,
//             child: DropdownButtonFormField<String?>(
//               value: type,
//               decoration: const InputDecoration(
//                 labelText: "Type",
//                 border: OutlineInputBorder(),
//               ),
//               items: const [
//                 DropdownMenuItem(value: null, child: Text("All")),
//                 DropdownMenuItem(
//                   value: "field_visit",
//                   child: Text("Field Visit"),
//                 ),
//                 DropdownMenuItem(
//                   value: "branch_visit",
//                   child: Text("Branch Visit"),
//                 ),
//                 DropdownMenuItem(
//                   value: "meal_break",
//                   child: Text("Meal Break"),
//                 ),
//               ],
//               onChanged: (v) {
//                 setState(() => type = v);
//                 _applyFilters(); // instant filter
//               },
//             ),
//           ),
//           SizedBox(
//             width: 120,
//             child: TextFormField(
//               initialValue: limit.toString(),
//               decoration: const InputDecoration(
//                 labelText: "Limit",
//                 border: OutlineInputBorder(),
//               ),
//               keyboardType: TextInputType.number,
//               onChanged: (v) {
//                 final n = int.tryParse(v);
//                 if (n != null && n > 0) {
//                   setState(() => limit = n);
//                 }
//               },
//             ),
//           ),
//           ElevatedButton.icon(
//             onPressed: fetchActivities,
//             icon: const Icon(Icons.search),
//             label: const Text("Apply"),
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
//                 DataColumn(label: Text("Email")),
//                 DataColumn(label: Text("Type")),
//                 DataColumn(label: Text("Start Time")),
//                 DataColumn(label: Text("End Time")),
//                 DataColumn(label: Text("Start Loc")),
//                 DataColumn(label: Text("End Loc")),
//                 DataColumn(label: Text("Field Visit ID")),
//                 DataColumn(label: Text("Map")),
//               ],
//               rows: filteredActivities.map<DataRow>((a) {
//                 return DataRow(
//                   cells: [
//                     DataCell(Text(a["id"]?.toString() ?? "-")),
//                     DataCell(Text(a["employee_email"] ?? "-")),
//                     DataCell(Text(a["activity_type"] ?? "-")),
//                     DataCell(Text(_fmt(a["start_time"]))),
//                     DataCell(Text(_fmt(a["end_time"]))),
//                     DataCell(Text(a["start_location"] ?? "-")),
//                     DataCell(Text(a["end_location"] ?? "-")),
//                     DataCell(Text(a["field_visit_id"]?.toString() ?? "-")),
//                     DataCell(
//                       IconButton(
//                         icon: const Icon(Icons.map),
//                         onPressed: () => _showMapDialog(a),
//                       ),
//                     ),
//                   ],
//                 );
//               }).toList(),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void _showMapDialog(dynamic activity) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Activity Locations"),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text("Start Location: ${activity["start_location"] ?? "N/A"}"),
//             const SizedBox(height: 8),
//             Text("End Location: ${activity["end_location"] ?? "N/A"}"),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text("Close"),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Admin Activities"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: fetchActivities,
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           _buildFilters(),
//           const Divider(height: 1),
//           Expanded(
//             child: isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : errorMessage != null
//                 ? Center(child: Text(errorMessage!))
//                 : filteredActivities.isEmpty
//                 ? const Center(child: Text("No activities found"))
//                 : Padding(
//                     padding: const EdgeInsets.all(8.0),
//                     child: _buildTable(),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'activity_map_view.dart';
import 'package:attendance_portal/utils/app_colors.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  bool isLoading = false;
  String? errorMessage;

  List<dynamic> activities = [];
  List<dynamic> filteredActivities = [];

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  final String baseUrl = "http://172.105.35.217/api";
  final String activitiesEndpoint = "/admin/activities";

  int limit = 100;
  String? type;
  bool includeTracking = true;
  bool includeActivityTracking = true;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _limitController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _limitController.text = limit.toString();
    fetchActivities();
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _searchController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token") ??
        prefs.getString("access_token") ??
        prefs.getString("jwt") ??
        prefs.getString("auth_token");
  }

  Uri _buildUri() {
    final params = <String, String>{
      "limit": limit.toString(),
      "include_tracking": includeTracking.toString(),
      "include_activity_tracking": includeActivityTracking.toString(),
    };

    return Uri.parse(
      baseUrl + activitiesEndpoint,
    ).replace(queryParameters: params);
  }

  Future<void> fetchActivities() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        throw Exception("No auth token found. Please login again.");
      }

      final url = _buildUri();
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
          final List<dynamic> data = decoded["data"]["activities"] ?? [];
          setState(() {
            activities = data;
            filteredActivities = _filterActivities(activities);
          });
        } else {
          setState(() => errorMessage = "API returned success=false");
        }
      } else {
        setState(() => errorMessage = "Server error: ${response.statusCode}");
      }
    } catch (e) {
      setState(() => errorMessage = "Error fetching activities: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  DateTime? _parseApiDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final normalized = raw.trim().replaceFirst(' ', 'T');
    return DateTime.tryParse(normalized);
  }

  List<dynamic> _filterActivities(List<dynamic> source) {
    List<dynamic> temp = List.from(source);

    if (type != null && type!.isNotEmpty) {
      temp = temp.where((a) => a["activity_type"] == type).toList();
    }

    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      temp = temp.where((a) {
        final email = (a["employee_email"] ?? "").toString().toLowerCase();
        final startLoc = (a["start_location"] ?? "").toString().toLowerCase();
        final endLoc = (a["end_location"] ?? "").toString().toLowerCase();
        final fieldVisitId = (a["field_visit_id"] ?? "")
            .toString()
            .toLowerCase();
        return email.contains(query) ||
            startLoc.contains(query) ||
            endLoc.contains(query) ||
            fieldVisitId.contains(query);
      }).toList();
    }

    if (_fromDate != null || _toDate != null) {
      temp = temp.where((a) {
        final start = _parseApiDateTime(a["start_time"]?.toString());
        if (start == null) return false;

        if (_fromDate != null) {
          final from = DateTime(
            _fromDate!.year,
            _fromDate!.month,
            _fromDate!.day,
          );
          final startOnly = DateTime(start.year, start.month, start.day);
          if (startOnly.isBefore(from)) return false;
        }

        if (_toDate != null) {
          final to = DateTime(_toDate!.year, _toDate!.month, _toDate!.day);
          final startOnly = DateTime(start.year, start.month, start.day);
          if (startOnly.isAfter(to)) return false;
        }

        return true;
      }).toList();
    }

    return temp;
  }

  void _applyFilters() {
    setState(() {
      filteredActivities = _filterActivities(activities);
    });
  }

  Future<void> _pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _fromDate = picked;
      filteredActivities = _filterActivities(activities);
    });
  }

  Future<void> _pickToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _toDate = picked;
      filteredActivities = _filterActivities(activities);
    });
  }

  void _clearInlineFilters() {
    setState(() {
      _searchController.clear();
      _limitController.text = limit.toString();
      type = null;
      _fromDate = null;
      _toDate = null;
      filteredActivities = _filterActivities(activities);
    });
  }

  String _fmt(String? dt) {
    if (dt == null || dt.isEmpty) return "-";
    try {
      final d = DateTime.parse(dt.replaceFirst(' ', 'T'));
      final day = d.day.toString().padLeft(2, '0');
      final month = d.month.toString().padLeft(2, '0');
      final year = d.year.toString();
      final hour = d.hour.toString().padLeft(2, '0');
      final minute = d.minute.toString().padLeft(2, '0');
      return "$day-$month-$year $hour:$minute";
    } catch (_) {
      return dt;
    }
  }

  String _fmtDateOnly(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final year = value.year.toString();
    return "$day/$month/$year";
  }

  String _formatActivityType(String? raw) {
    if (raw == null || raw.isEmpty) return "-";
    switch (raw) {
      case "field_visit":
        return "Field Visit";
      case "branch_visit":
        return "Branch Visit";
      case "meal_break":
        return "Meal Break";
      default:
        return raw
            .replaceAll('_', ' ')
            .split(' ')
            .map((part) {
              if (part.isEmpty) return part;
              return part[0].toUpperCase() + part.substring(1);
            })
            .join(' ');
    }
  }

  InputDecoration _filterInputDecoration({
    required String hintText,
    String? labelText,
  }) {
    return InputDecoration(
      hintText: hintText,
      labelText: labelText,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD9D9E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Appcolors.buttonColor, width: 1.3),
      ),
    );
  }

  Widget _buildFilters() {
    const controlHeight = 48.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 270,
              height: controlHeight,
              child: TextFormField(
                controller: _searchController,
                decoration: _filterInputDecoration(
                  hintText: "Search email, location, ID",
                ),
                onChanged: (_) => _applyFilters(),
              ),
            ),
            SizedBox(
              width: 190,
              height: controlHeight,
              child: DropdownButtonFormField<String?>(
                initialValue: type,
                decoration: _filterInputDecoration(
                  hintText: "All",
                  labelText: "Type",
                ),
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                items: const [
                  DropdownMenuItem(value: null, child: Text("All")),
                  DropdownMenuItem(
                    value: "field_visit",
                    child: Text("Field Visit"),
                  ),
                  DropdownMenuItem(
                    value: "branch_visit",
                    child: Text("Branch Visit"),
                  ),
                  DropdownMenuItem(
                    value: "meal_break",
                    child: Text("Meal Break"),
                  ),
                ],
                onChanged: (v) {
                  setState(() => type = v);
                  _applyFilters();
                },
              ),
            ),
            SizedBox(
              height: controlHeight,
              child: OutlinedButton.icon(
                onPressed: _pickFromDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  _fromDate == null ? "From Date" : _fmtDateOnly(_fromDate!),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  side: const BorderSide(color: Color(0xFF7B6F98)),
                ),
              ),
            ),
            SizedBox(
              height: controlHeight,
              child: OutlinedButton.icon(
                onPressed: _pickToDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  _toDate == null ? "To Date" : _fmtDateOnly(_toDate!),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  side: const BorderSide(color: Color(0xFF7B6F98)),
                ),
              ),
            ),
            SizedBox(
              width: 110,
              height: controlHeight,
              child: TextFormField(
                controller: _limitController,
                decoration: _filterInputDecoration(
                  hintText: "100",
                  labelText: "Limit",
                ),
                keyboardType: TextInputType.number,
                onChanged: (v) {
                  final n = int.tryParse(v.trim());
                  if (n != null && n > 0) {
                    setState(() => limit = n);
                  }
                },
              ),
            ),
            SizedBox(
              height: controlHeight,
              child: ElevatedButton.icon(
                onPressed: fetchActivities,
                icon: const Icon(Icons.search, size: 18),
                label: const Text("Fetch"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFECE7F4),
                  foregroundColor: const Color(0xFF5F4B8B),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: controlHeight,
              child: TextButton.icon(
                onPressed: _clearInlineFilters,
                icon: const Icon(Icons.clear, size: 18),
                label: const Text("Clear"),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF6B5D8A),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: const Color(0xFFF9F9FB),
          child: Padding(
            padding: const EdgeInsets.all(12),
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
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          const Color(0xFFF2F2F5),
                        ),
                        dataRowColor: WidgetStateProperty.all(Colors.white),
                        columnSpacing: 24,
                        headingTextStyle: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        columns: const [
                          DataColumn(label: Text("ID")),
                          DataColumn(label: Text("Email")),
                          DataColumn(label: Text("Type")),
                          DataColumn(label: Text("Start Time")),
                          DataColumn(label: Text("End Time")),
                          DataColumn(label: Text("Start Loc")),
                          DataColumn(label: Text("End Loc")),
                          DataColumn(label: Text("Field Visit ID")),
                          DataColumn(
                            label: Text("Map"),
                            tooltip: "click on the map to view the route",
                          ),
                        ],
                        rows: filteredActivities.asMap().entries.map<DataRow>((
                          entry,
                        ) {
                          final a = entry.value;
                          return DataRow(
                            cells: [
                              DataCell(Text(a["id"]?.toString() ?? "-")),
                              DataCell(Text(a["employee_email"] ?? "-")),
                              DataCell(
                                Text(_formatActivityType(a["activity_type"])),
                              ),
                              DataCell(Text(_fmt(a["start_time"]))),
                              DataCell(Text(_fmt(a["end_time"]))),
                              DataCell(Text(a["start_location"] ?? "-")),
                              DataCell(Text(a["end_location"] ?? "-")),
                              DataCell(
                                Text(a["field_visit_id"]?.toString() ?? "-"),
                              ),
                              DataCell(
                                IconButton(
                                  icon: const Icon(Icons.map_outlined),
                                  tooltip: "View Map",
                                  onPressed: () => _showMapDialog(a),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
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

  LatLng? _parseLatLng(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.trim();
    if (cleaned.isEmpty || cleaned == "-" || cleaned.toLowerCase() == "n/a") {
      return null;
    }

    // Prefer labeled values when present (e.g., "lat: 12.34, lng: 56.78").
    final labeledLat = RegExp(
      r"(?:lat|latitude)\s*[:=]\s*(-?\d+(?:\.\d+)?)",
      caseSensitive: false,
    ).firstMatch(cleaned);
    final labeledLng = RegExp(
      r"(?:lng|lon|longitude)\s*[:=]\s*(-?\d+(?:\.\d+)?)",
      caseSensitive: false,
    ).firstMatch(cleaned);
    if (labeledLat != null && labeledLng != null) {
      final lat = double.tryParse(labeledLat.group(1) ?? "");
      final lng = double.tryParse(labeledLng.group(1) ?? "");
      if (_isValidLat(lat) && _isValidLng(lng)) {
        return LatLng(lat!, lng!);
      }
    }

    final matches = RegExp(r"-?\d+(?:\.\d+)?").allMatches(cleaned).toList();
    if (matches.length < 2) return null;
    final numbers = matches
        .map((m) => double.tryParse(m.group(0) ?? ""))
        .whereType<double>()
        .toList();
    if (numbers.length < 2) return null;

    // Find the first adjacent pair that looks like a valid lat/lng.
    for (var i = 0; i < numbers.length - 1; i++) {
      final a = numbers[i];
      final b = numbers[i + 1];
      if (_isValidLat(a) && _isValidLng(b)) {
        return LatLng(a, b);
      }
      if (_isValidLat(b) && _isValidLng(a)) {
        return LatLng(b, a);
      }
    }

    return null;
  }

  bool _isValidLat(double? value) {
    if (value == null) return false;
    return value >= -90 && value <= 90;
  }

  bool _isValidLng(double? value) {
    if (value == null) return false;
    return value >= -180 && value <= 180;
  }

  String _formatLatLng(LatLng? value) {
    if (value == null) return "N/A";
    return "${value.latitude.toStringAsFixed(6)}, ${value.longitude.toStringAsFixed(6)}";
  }

  void _showMapDialog(dynamic activity) {
    final start = _parseLatLng(activity["start_location"]);
    final end = _parseLatLng(activity["end_location"]);
    final hasCoords = start != null || end != null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Activity Locations"),
        content: SizedBox(
          width: math.min(MediaQuery.sizeOf(context).width * 0.9, 720),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!hasCoords)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text("No coordinates available for this activity."),
                )
              else
                ActivityMapView(
                  start: start,
                  end: end,
                  height: math.min(
                    MediaQuery.sizeOf(context).height * 0.45,
                    360,
                  ),
                ),
              const SizedBox(height: 12),
              Text("Start: ${_formatLatLng(start)}"),
              const SizedBox(height: 4),
              Text("End: ${_formatLatLng(end)}"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Close"),
          ),
        ],
      ),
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
        title: const Text("Activity Tracking"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchActivities,
            tooltip: "Refresh",
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          const SizedBox(height: 8),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                ? Center(child: Text(errorMessage!))
                : filteredActivities.isEmpty
                ? const Center(child: Text("No activities found"))
                : Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: _buildTable(),
                  ),
          ),
        ],
      ),
    );
  }
}
