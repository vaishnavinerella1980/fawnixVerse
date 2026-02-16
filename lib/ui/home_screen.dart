import 'package:attendance_portal/ui/activity_screen.dart';
import 'package:attendance_portal/ui/compoff_screen.dart';
import 'package:attendance_portal/ui/employee_table.dart';
import 'package:attendance_portal/ui/homepage.dart';
import 'package:attendance_portal/ui/lead_management/assign_leads_screen.dart';
import 'package:attendance_portal/ui/lead_management/leads_history_screen.dart';
import 'package:attendance_portal/ui/leaves_table.dart';
import 'package:attendance_portal/ui/login_screen.dart' show LoginScreen;
import 'package:attendance_portal/ui/task_management/assign_tasks_screen.dart';
import 'package:attendance_portal/ui/task_management/create_projects_screen.dart';
import 'package:attendance_portal/ui/task_management/create_tasks_screen.dart';
import 'package:attendance_portal/utils/app_colors.dart';
import 'package:attendance_portal/utils/app_fonts.dart';
import 'package:attendance_portal/utils/enums.dart';
import 'package:attendance_portal/utils/images.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  bool _attendanceExpanded = true;
  bool _leadsExpanded = true;
  bool _tasksExpanded = true;

  /// ================= USER PROFILE DATA =================
  final Map<String, String> userProfile = {
    "name": "User",
    "role": "employee",
    "email": "-",
    "empCode": "-",
  };

  /// ================= FILTER STATE =================
  TimeRange selectedRange = TimeRange.today;
  DateTimeRange? customRange;

  @override
  void initState() {
    super.initState();
    _loadLoggedInUserProfile();
  }

  Future<void> _loadLoggedInUserProfile() async {
    final prefs = await SharedPreferences.getInstance();

    final empCode = prefs.getString('emp_code')?.trim();
    final empName = prefs.getString('emp_full_name')?.trim();
    final empEmail = prefs.getString('emp_email')?.trim();
    final role = prefs.getString('userRole')?.trim();

    if (!mounted) return;
    setState(() {
      userProfile["name"] = (empName?.isNotEmpty ?? false) ? empName! : "User";
      userProfile["email"] = (empEmail?.isNotEmpty ?? false) ? empEmail! : "-";
      userProfile["empCode"] = (empCode?.isNotEmpty ?? false) ? empCode! : "-";
      userProfile["role"] = (role?.isNotEmpty ?? false) ? role! : "employee";
    });
  }

  /// ================= FILTER =================
  // void openFilterSheet() {
  //   showModalBottomSheet(
  //     context: context,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  //     ),
  //     builder: (_) {
  //       return Padding(
  //         padding: const EdgeInsets.all(16),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Text("Select Time Range", style: w500_16Poppins()),
  //             height15,
  //             _filterOption("Today", TimeRange.today),
  //             _filterOption("This Week", TimeRange.week),
  //             _filterOption("This Month", TimeRange.month),
  //             ListTile(
  //               title: const Text("Custom Range"),
  //               trailing: const Icon(Icons.calendar_today_outlined),
  //               onTap: () async {
  //                 final picked = await showDateRangePicker(
  //                   context: context,
  //                   firstDate: DateTime(2023),
  //                   lastDate: DateTime.now(),
  //                 );
  //                 if (picked != null) {
  //                   setState(() {
  //                     selectedRange = TimeRange.custom;
  //                     customRange = picked;
  //                   });
  //                   Navigator.pop(context);
  //                 }
  //               },
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  Widget _filterOption(String title, TimeRange range) {
    return ListTile(
      title: Text(title),
      trailing: selectedRange == range
          ? const Icon(Icons.check, color: Colors.green)
          : null,
      onTap: () {
        setState(() {
          selectedRange = range;
          customRange = null;
        });
        Navigator.pop(context);
      },
    );
  }

  /// ================= NOTIFICATIONS =================
  void showNotifications() {
    showMenu(
      context: context,
      position: const RelativeRect.fromLTRB(1000, 80, 20, 0),
      items: const [
        PopupMenuItem(child: Text("Employee 1 checked in")),
        PopupMenuItem(child: Text("Employee 2 on break")),
        PopupMenuItem(child: Text("New leave request")),
      ],
    );
  }

  /// ================= USER MENU =================
  void showUserMenu() {
    showMenu(
      context: context,
      position: const RelativeRect.fromLTRB(1050, 80, 20, 0),
      items: [
        PopupMenuItem(
          child: const Text("Profile"),
          onTap: () => Future.delayed(Duration.zero, () => showProfileSheet()),
        ),
        PopupMenuItem(
          child: const Text("Logout"),
          onTap: () => Future.delayed(Duration.zero, () => logout(context)),
        ),
      ],
    );
  }

  /// ================= PROFILE =================
  void showProfileSheet() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        final fullName = userProfile["name"] ?? "User";
        final nameParts = fullName.split(" ");
        final firstName = nameParts.isNotEmpty ? nameParts.first : fullName;
        final lastName = nameParts.length > 1
            ? nameParts.sublist(1).join(" ")
            : " ";
        final empCode = userProfile["empCode"] ?? "-";
        final role = userProfile["role"] ?? "employee";

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: DefaultTextStyle.merge(
              style: w400_14Poppins(),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor: Colors.deepPurple,
                              child: Text(
                                _initialFromText(fullName),
                                style: w500_20Poppins(color: Colors.white),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                        width15,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(fullName, style: w600_16Poppins()),
                              const SizedBox(height: 4),
                              Text(
                                userProfile["email"] ?? "-",
                                style: w400_13Poppins(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 16),
                    _profileFieldRow(
                      label: "Name",
                      child: Row(
                        children: [
                          Expanded(child: _profileFieldBox(value: firstName)),
                          const SizedBox(width: 8),
                          Expanded(child: _profileFieldBox(value: lastName)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _profileFieldRow(
                      label: "Email address",
                      child: _profileFieldBox(
                        value: userProfile["email"] ?? "-",
                        leading: Icons.email_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _profileFieldRow(
                      label: "Employee code",
                      child: _profileFieldBox(
                        value: empCode,
                        leading: Icons.badge_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _profileFieldRow(
                      label: "Role",
                      child: _profileFieldBox(
                        value: role,
                        leading: Icons.work_outline,
                      ),
                    ),
                    // const SizedBox(height: 20),
                    // Row(
                    //   children: [
                    //     TextButton.icon(
                    //       onPressed: () {
                    //         Navigator.pop(context);
                    //         logout(context);
                    //       },
                    //       style: TextButton.styleFrom(
                    //         foregroundColor: Colors.red.shade600,
                    //       ),
                    //       icon: const Icon(Icons.delete_outline),
                    //       label: const Text("Delete user"),
                    //     ),
                    //     const Spacer(),
                    //     OutlinedButton(
                    //       onPressed: () => Navigator.pop(context),
                    //       style: OutlinedButton.styleFrom(
                    //         padding: const EdgeInsets.symmetric(
                    //           horizontal: 16,
                    //           vertical: 10,
                    //         ),
                    //         foregroundColor: Colors.black87,
                    //         side: BorderSide(color: Colors.grey.shade300),
                    //         shape: RoundedRectangleBorder(
                    //           borderRadius: BorderRadius.circular(8),
                    //         ),
                    //       ),
                    //       child: const Text("Cancel"),
                    //     ),
                    //     const SizedBox(width: 8),
                    //     ElevatedButton(
                    //       onPressed: () {
                    //         Navigator.pop(context);
                    //       },
                    //       style: ElevatedButton.styleFrom(
                    //         backgroundColor: Colors.black87,
                    //         foregroundColor: Colors.white,
                    //         padding: const EdgeInsets.symmetric(
                    //           horizontal: 16,
                    //           vertical: 10,
                    //         ),
                    //         shape: RoundedRectangleBorder(
                    //           borderRadius: BorderRadius.circular(8),
                    //         ),
                    //       ),
                    //       child: const Text("Save changes"),
                    //     ),
                    //   ],
                    // ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _profileFieldRow({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: w500_14Poppins()),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _profileFieldBox({required String value, IconData? leading}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE4E6EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            Icon(leading, size: 16, color: Colors.grey),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(value, style: w400_14Poppins())),
        ],
      ),
    );
  }

  Widget _profileRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          width10,
          Text("$label:", style: w500_14Poppins()),
          width10,
          Expanded(child: Text(value, style: w400_14Poppins())),
        ],
      ),
    );
  }

  String _initialFromText(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'U';
    return trimmed[0].toUpperCase();
  }

  String _avatarLabel() {
    final roleText = (userProfile["role"] ?? "").trim();
    if (roleText.isNotEmpty) {
      return roleText.length >= 2
          ? roleText.substring(0, 2).toUpperCase()
          : roleText.toUpperCase();
    }

    return _initialFromText(userProfile["name"] ?? "User");
  }

  /// ================= LOGOUT =================
  void logout(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // user must tap Yes or No
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text("Confirm Logout", textAlign: TextAlign.center),
          content: const Text(
            "Are you sure you want to logout?",
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          actions: [
            SizedBox(
              width: 120,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(dialogContext); // Close dialog
                },
                child: const Text("No"),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 120,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Appcolors.buttonColor, // your theme color
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(dialogContext); // Close dialog first

                  // ✅ Navigate to Login and clear stack
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) =>
                          const LoginScreen(), // 👈 change if name differs
                    ),
                    (route) => false,
                  );
                },
                child: const Text("Yes"),
              ),
            ),
          ],
        );
      },
    );
  }

  /// ================= SCREEN SWITCH =================
  Widget getSelectedScreen() {
    switch (selectedIndex) {
      case 0:
        return HomePage();
      case 1:
        return EmployeeTable();
      case 2:
        return ActivityScreen();
      case 3:
        return LeavesTable();
      case 4:
        return const CompoffScreen();
      case 5:
        return const AssignLeadsScreen();
      case 6:
        return const LeadsHistoryScreen();
      case 7:
        return const CreateProjectsScreen();
      case 8:
        return const CreateTasksScreen();
      case 9:
        return const AssignTasksScreen();
      default:
        return const Center(child: Text('Unknown tab'));
    }
  }

  /// ================= SIDEBAR =================
  Widget _buildRefinedSideMenu() {
    return Container(
      width: 220,
      color: Colors.white,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  MouseRegion(
                    onEnter: (_) {
                      if (!_attendanceExpanded) {
                        setState(() => _attendanceExpanded = true);
                      }
                    },
                    onExit: (_) {
                      if (_attendanceExpanded) {
                        setState(() => _attendanceExpanded = false);
                      }
                    },
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.assignment_turned_in_outlined,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      "Attendance",
                                      style: w600_16Poppins(),
                                    ),
                                  ),
                                  Icon(
                                    _attendanceExpanded
                                        ? Icons.expand_less
                                        : Icons.expand_more,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_attendanceExpanded) ...[
                          _sideMenuItem(
                            label: "Attendance Management",
                            icon: Icons.home_outlined,
                            index: 0,
                          ),
                          _sideMenuItem(
                            label: "Employee Table",
                            icon: Icons.person_outline,
                            index: 1,
                          ),
                          _sideMenuItem(
                            label: "Activity Tracking",
                            icon: Icons.map_outlined,
                            index: 2,
                          ),
                          _sideMenuItem(
                            label: "Leave Management",
                            icon: Icons.event_note_outlined,
                            index: 3,
                          ),
                          _sideMenuItem(
                            label: "CompOff Records",
                            icon: Icons.access_time_outlined,
                            index: 4,
                          ),
                        ],
                      ],
                    ),
                  ),
                  MouseRegion(
                    onEnter: (_) {
                      if (!_leadsExpanded) {
                        setState(() => _leadsExpanded = true);
                      }
                    },
                    onExit: (_) {
                      if (_leadsExpanded) {
                        setState(() => _leadsExpanded = false);
                      }
                    },
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.work_outline, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      "Lead Management",
                                      style: w600_16Poppins(),
                                    ),
                                  ),
                                  Icon(
                                    _leadsExpanded
                                        ? Icons.expand_less
                                        : Icons.expand_more,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_leadsExpanded) ...[
                          _sideMenuItem(
                            label: "Assign Leads",
                            icon: Icons.assignment_ind_outlined,
                            index: 5,
                          ),
                          _sideMenuItem(
                            label: "Leads History",
                            icon: Icons.history_outlined,
                            index: 6,
                          ),
                        ],
                      ],
                    ),
                  ),
                  MouseRegion(
                    onEnter: (_) {
                      if (!_tasksExpanded) {
                        setState(() => _tasksExpanded = true);
                      }
                    },
                    onExit: (_) {
                      if (_tasksExpanded) {
                        setState(() => _tasksExpanded = false);
                      }
                    },
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.task_alt_outlined, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      "Task Management",
                                      style: w600_16Poppins(),
                                    ),
                                  ),
                                  Icon(
                                    _tasksExpanded
                                        ? Icons.expand_less
                                        : Icons.expand_more,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_tasksExpanded) ...[
                          _sideMenuItem(
                            label: "Create Projects",
                            icon: Icons.folder_open_outlined,
                            index: 7,
                          ),
                          _sideMenuItem(
                            label: "Create Tasks",
                            icon: Icons.playlist_add_outlined,
                            index: 8,
                          ),
                          _sideMenuItem(
                            label: "Assign Tasks",
                            icon: Icons.assignment_outlined,
                            index: 9,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Colors.grey),
            onPressed: () => logout(context),
          ),
        ],
      ),
    );
  }

  Widget _sideMenuItem({
    required String label,
    required IconData icon,
    required int index,
  }) {
    final bool isSelected = selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: () => setState(() => selectedIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.black.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.black87 : Colors.grey,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: w500_14Poppins(
                    color: isSelected ? Colors.black87 : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.appBackground,
      appBar: AppBar(
        backgroundColor: Appcolors.appBarBackground,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Image.asset(AppImages.applogo, height: 26),
            const Spacer(),
            // IconButton(
            //   icon: const Icon(Icons.filter_alt_outlined),
            //   onPressed: openFilterSheet,
            // ),
            IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: showNotifications,
            ),
            GestureDetector(
              onTap: showUserMenu,
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.deepPurple,
                child: Text(
                  _avatarLabel(),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
      body: Row(
        children: [
          _buildRefinedSideMenu(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: getSelectedScreen(),
            ),
          ),
        ],
      ),
    );
  }
}

extension RoleExtension on String? {
  bool get isAdmin => this?.toLowerCase() == 'admin';
  bool get isUser => this?.toLowerCase() == 'user';
}
