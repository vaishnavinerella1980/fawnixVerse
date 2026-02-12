import 'package:attendance_portal/providers/get_employee_provider.dart';
import 'package:attendance_portal/model/getallemployees.dart';
import 'package:attendance_portal/utils/app_fonts.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class EmployeeTable extends StatefulWidget {
  const EmployeeTable({super.key});

  @override
  State<EmployeeTable> createState() => _EmployeeTableState();
}

class _EmployeeTableState extends State<EmployeeTable> {
  late GetEmployeeProvider getEmployeeProvider;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getEmployeeProvider = Provider.of<GetEmployeeProvider>(
        context,
        listen: false,
      );
      getEmployeeProvider.getEmployees(context);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Datum> _filterEmployees(List<Datum> employees) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return employees;
    return employees.where((emp) {
      final name = (emp.empFullName ?? "").toLowerCase();
      final email = (emp.empEmail ?? "").toLowerCase();
      final code = (emp.empCode).toLowerCase();
      return name.contains(query) || email.contains(query) || code.contains(query);
    }).toList();
  }

  // ================= VIEW =================
  void _showViewDialog(BuildContext context, emp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Employee Details', style: w600_16Poppins()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow('Emp Code', emp.empCode),
            _detailRow('Name', emp.empFullName),
            _detailRow('Phone', emp.empContact ?? '-'),
            _detailRow('Email', emp.empEmail ?? '-'),
            _detailRow('Status', emp.isActive == true ? 'Active' : 'Inactive'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // ================= DELETE =================
  void _confirmDelete(BuildContext context, emp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Employee', style: w600_16Poppins()),
        content: Text(
          'Are you sure you want to delete ${emp.empFullName}?',
          style: w400_15Poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await Provider.of<GetEmployeeProvider>(
                context,
                listen: false,
              ).deleteEmployee(context, emp.empCode);

              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          style: w400_15Poppins(color: Colors.black),
          children: [
            TextSpan(text: '$label: ', style: w600_16Poppins()),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  // ================= TABLE ROWS =================
  List<DataRow> _buildRows(List<Datum> employees) {
    return List.generate(employees.length, (index) {
      final emp = employees[index];

      return DataRow(
        cells: [
          DataCell(Text('${index + 1}', style: w400_14Poppins())),
          DataCell(Text(emp.empCode, style: w400_14Poppins())),
          DataCell(
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 220.w),
              child: Text(emp.empFullName, style: w400_14Poppins()),
            ),
          ),
          DataCell(
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.visibility, size: 18),
                  onPressed: () => _showViewDialog(context, emp),
                  tooltip: 'View',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                  onPressed: () => _confirmDelete(context, emp),
                  tooltip: 'Delete',
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Consumer<GetEmployeeProvider>(
      builder: (context, provider, _) {
        final employees = _filterEmployees(provider.employeeList);
        return Container(
          padding: const EdgeInsets.all(16),
          height: 520.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 40,
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                  decoration: InputDecoration(
                    hintText: "Search employee",
                    prefixIcon: const Icon(Icons.search, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : employees.isEmpty
                    ? Center(
                        child: Text(
                          'No employees found',
                          style: w400_14Poppins(color: Colors.grey),
                        ),
                      )
                    : DataTable2(
                        headingRowDecoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        columnSpacing: 16,
                        horizontalMargin: 16,
                        columns: [
                          DataColumn2(
                            label: Text('S.No', style: w500_14Poppins()),
                            size: ColumnSize.S,
                          ),
                          DataColumn2(
                            label: Text('Emp ID', style: w500_14Poppins()),
                            size: ColumnSize.S,
                          ),
                          DataColumn2(
                            label: Text('Employee Name', style: w500_14Poppins()),
                            size: ColumnSize.M,
                          ),
                          DataColumn2(
                            label: Text('Actions', style: w500_14Poppins()),
                            size: ColumnSize.M,
                          ),
                        ],
                        rows: _buildRows(employees),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
