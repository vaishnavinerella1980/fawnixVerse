import 'dart:convert';

import 'package:attendance_portal/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CompoffScreen extends StatefulWidget {
  const CompoffScreen({super.key});

  @override
  State<CompoffScreen> createState() => _CompoffScreenState();
}

class _CompoffScreenState extends State<CompoffScreen> {
  final String _baseUrl = "http://172.105.35.217/api";
  final String _endpoint = "/admin/overtime-records";

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _empCodeController = TextEditingController();
  final TextEditingController _limitController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  List<dynamic> _records = [];
  int _count = 0;

  String? _selectedStatus;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    fetchCompoffRecords();
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _empCodeController.dispose();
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

  String _twoDigits(int value) => value.toString().padLeft(2, "0");

  String _apiDate(DateTime value) {
    final year = value.year.toString();
    final month = _twoDigits(value.month);
    final day = _twoDigits(value.day);
    return "$year-$month-$day";
  }

  Uri _buildUri() {
    final queryParameters = <String, String>{};

    final limitValue = int.tryParse(_limitController.text.trim());
    if (_limitController.text.trim().isNotEmpty &&
        limitValue != null &&
        limitValue > 0) {
      queryParameters["limit"] = limitValue.toString();
    }

    final empCode = _empCodeController.text.trim();
    if (empCode.isNotEmpty) {
      queryParameters["emp_code"] = empCode;
    }

    if (_selectedStatus != null && _selectedStatus!.isNotEmpty) {
      queryParameters["status"] = _selectedStatus!;
    }

    if (_fromDate != null) {
      queryParameters["from_date"] = _apiDate(_fromDate!);
    }

    if (_toDate != null) {
      queryParameters["to_date"] = _apiDate(_toDate!);
    }

    return Uri.parse("$_baseUrl$_endpoint").replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
  }

  String _friendlyErrorMessage(String raw) {
    final normalized = raw.toLowerCase();
    if (normalized.contains("column o.overtime_date does not exist")) {
      return "Unable to fetch records due to a backend column mismatch (overtime_date). Please contact backend team.";
    }
    if (normalized.contains("access denied")) {
      return "Access denied. HR or DevTester role is required.";
    }
    if (normalized.contains("invalid from_date format")) {
      return "Invalid From Date. Use YYYY-MM-DD.";
    }
    if (normalized.contains("invalid to_date format")) {
      return "Invalid To Date. Use YYYY-MM-DD.";
    }
    return raw;
  }

  DateTime? _tryParseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final normalized = raw.trim().replaceFirst(" ", "T");
    return DateTime.tryParse(normalized);
  }

  List<dynamic> _applyClientFilters(List<dynamic> records) {
    final empCodeFilter = _empCodeController.text.trim().toLowerCase();
    final statusFilter = _selectedStatus?.trim().toLowerCase();
    final limitValue = int.tryParse(_limitController.text.trim());

    var filtered = records.where((item) {
      if (item is! Map) return false;

      final empCode = (item["emp_code"] ?? "").toString().trim().toLowerCase();
      final status = (item["status"] ?? "").toString().trim().toLowerCase();
      final overtimeDate = _tryParseDate(item["overtime_date"]?.toString());

      if (empCodeFilter.isNotEmpty && !empCode.contains(empCodeFilter)) {
        return false;
      }

      if (statusFilter != null &&
          statusFilter.isNotEmpty &&
          status != statusFilter) {
        return false;
      }

      if (_fromDate != null) {
        if (overtimeDate == null) return false;
        final fromDateOnly = DateTime(
          _fromDate!.year,
          _fromDate!.month,
          _fromDate!.day,
        );
        final overtimeDateOnly = DateTime(
          overtimeDate.year,
          overtimeDate.month,
          overtimeDate.day,
        );
        if (overtimeDateOnly.isBefore(fromDateOnly)) {
          return false;
        }
      }

      if (_toDate != null) {
        if (overtimeDate == null) return false;
        final toDateOnly = DateTime(
          _toDate!.year,
          _toDate!.month,
          _toDate!.day,
        );
        final overtimeDateOnly = DateTime(
          overtimeDate.year,
          overtimeDate.month,
          overtimeDate.day,
        );
        if (overtimeDateOnly.isAfter(toDateOnly)) {
          return false;
        }
      }

      return true;
    }).toList();

    if (limitValue != null && limitValue > 0 && filtered.length > limitValue) {
      filtered = filtered.take(limitValue).toList();
    }

    return filtered;
  }

  Future<void> fetchCompoffRecords() async {
    if (_fromDate != null && _toDate != null && _fromDate!.isAfter(_toDate!)) {
      setState(() {
        _errorMessage = "From date cannot be after To date.";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        throw Exception("No auth token found. Please login again.");
      }

      final response = await http.get(
        _buildUri(),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      final Map<String, dynamic> decoded =
          json.decode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && decoded["success"] == true) {
        final data = decoded["data"] as Map<String, dynamic>? ?? {};
        final serverRecords = (data["overtime_records"] as List?) ?? [];
        final filteredRecords = _applyClientFilters(serverRecords);
        setState(() {
          _records = filteredRecords;
          _count = filteredRecords.length;
        });
        return;
      }

      final message = (decoded["message"] ?? "Request failed").toString();
      setState(() {
        _records = [];
        _count = 0;
        _errorMessage = _friendlyErrorMessage(message);
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Error fetching compoff records: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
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
    });
  }

  void _clearFilters() {
    setState(() {
      _empCodeController.clear();
      _limitController.clear();
      _selectedStatus = null;
      _fromDate = null;
      _toDate = null;
      _errorMessage = null;
    });
    fetchCompoffRecords();
  }

  String _displayDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return "-";
    try {
      final dt = DateTime.parse(raw.trim());
      return "${_twoDigits(dt.day)}-${_twoDigits(dt.month)}-${dt.year}";
    } catch (_) {
      return raw;
    }
  }

  String _displayDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return "-";
    try {
      final normalized = raw.trim().replaceFirst(" ", "T");
      final dt = DateTime.parse(normalized);
      final date = "${_twoDigits(dt.day)}-${_twoDigits(dt.month)}-${dt.year}";
      final time = "${_twoDigits(dt.hour)}:${_twoDigits(dt.minute)}";
      return "$date $time";
    } catch (_) {
      return raw;
    }
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case "approved":
      case "eligible":
        return Colors.green.shade700;
      case "requested":
        return Colors.orange.shade700;
      case "rejected":
      case "expired":
        return Colors.red.shade700;
      case "utilized":
        return Colors.blue.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  InputDecoration _inputDecoration({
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
              width: 170,
              height: controlHeight,
              child: TextField(
                controller: _empCodeController,
                decoration: _inputDecoration(
                  hintText: "EMP001",
                  labelText: "Emp Code",
                ),
              ),
            ),
            SizedBox(
              width: 200,
              height: controlHeight,
              child: DropdownButtonFormField<String?>(
                initialValue: _selectedStatus,
                decoration: _inputDecoration(
                  hintText: "All",
                  labelText: "Status",
                ),
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                items: const [
                  DropdownMenuItem(value: null, child: Text("All")),
                  DropdownMenuItem(value: "eligible", child: Text("Eligible")),
                  DropdownMenuItem(
                    value: "requested",
                    child: Text("Requested"),
                  ),
                  DropdownMenuItem(value: "approved", child: Text("Approved")),
                  DropdownMenuItem(value: "rejected", child: Text("Rejected")),
                  DropdownMenuItem(value: "expired", child: Text("Expired")),
                  DropdownMenuItem(value: "utilized", child: Text("Utilized")),
                ],
                onChanged: (value) {
                  setState(() => _selectedStatus = value);
                },
              ),
            ),
            SizedBox(
              height: controlHeight,
              child: OutlinedButton.icon(
                onPressed: _pickFromDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  _fromDate == null
                      ? "From Date"
                      : "${_twoDigits(_fromDate!.day)}/${_twoDigits(_fromDate!.month)}/${_fromDate!.year}",
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: controlHeight,
              child: OutlinedButton.icon(
                onPressed: _pickToDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  _toDate == null
                      ? "To Date"
                      : "${_twoDigits(_toDate!.day)}/${_twoDigits(_toDate!.month)}/${_toDate!.year}",
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 110,
              height: controlHeight,
              child: TextField(
                controller: _limitController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration(
                  hintText: "100",
                  labelText: "Limit",
                ),
              ),
            ),
            SizedBox(
              height: controlHeight,
              child: ElevatedButton.icon(
                onPressed: fetchCompoffRecords,
                icon: const Icon(Icons.search, size: 18),
                label: const Text("Fetch"),
                style: ElevatedButton.styleFrom(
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
                onPressed: _clearFilters,
                icon: const Icon(Icons.clear, size: 18),
                label: const Text("Clear"),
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
          color: const Color(0xFFF9F9FB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
                        columnSpacing: 20,
                        columns: const [
                          DataColumn(label: Text("ID")),
                          DataColumn(label: Text("Emp Code")),
                          DataColumn(label: Text("Name")),
                          DataColumn(label: Text("Email")),
                          DataColumn(label: Text("Designation")),
                          DataColumn(label: Text("Overtime Date")),
                          DataColumn(label: Text("Extra Hours")),
                          DataColumn(label: Text("CompOff Days")),
                          DataColumn(label: Text("Status")),
                          DataColumn(label: Text("Created At")),
                        ],
                        rows: _records.map<DataRow>((record) {
                          final status = (record["status"] ?? "-").toString();
                          return DataRow(
                            cells: [
                              DataCell(Text(record["id"]?.toString() ?? "-")),
                              DataCell(Text(record["emp_code"] ?? "-")),
                              DataCell(Text(record["emp_full_name"] ?? "-")),
                              DataCell(Text(record["emp_email"] ?? "-")),
                              DataCell(Text(record["emp_designation"] ?? "-")),
                              DataCell(
                                Text(
                                  _displayDate(
                                    record["overtime_date"]?.toString(),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(record["extra_hours"]?.toString() ?? "-"),
                              ),
                              DataCell(
                                Text(record["compoff_days"]?.toString() ?? "-"),
                              ),
                              DataCell(
                                Text(
                                  _capitalize(status),
                                  style: TextStyle(color: _statusColor(status)),
                                ),
                              ),
                              DataCell(
                                Text(
                                  _displayDateTime(
                                    record["created_at"]?.toString(),
                                  ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.appBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: Text("CompOff Records ($_count)"),
        actions: [
          IconButton(
            onPressed: fetchCompoffRecords,
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh",
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(child: Text(_errorMessage!))
                : _records.isEmpty
                ? const Center(child: Text("No compoff records found"))
                : Padding(
                    padding: const EdgeInsets.all(12),
                    child: _buildTable(),
                  ),
          ),
        ],
      ),
    );
  }
}
