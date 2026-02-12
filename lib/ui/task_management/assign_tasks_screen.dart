import 'package:attendance_portal/utils/app_fonts.dart';
import 'package:flutter/material.dart';

class AssignTasksScreen extends StatefulWidget {
  const AssignTasksScreen({super.key});

  @override
  State<AssignTasksScreen> createState() => _AssignTasksScreenState();
}

class _AssignTasksScreenState extends State<AssignTasksScreen> {
  String? _selectedEmployee;
  String? _selectedProject;
  String? _selectedTask;

  static const List<String> _employees = <String>[
    'Aarav Patel',
    'Neha Sharma',
    'Rohan Gupta',
  ];

  static const List<String> _projects = <String>[
    'Attendance Revamp',
    'CRM Sync',
    'Mobile Dashboard',
  ];

  static const List<String> _tasks = <String>[
    'UI Review',
    'API Integration',
    'QA Validation',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Assign Tasks', style: w600_16Poppins()),
        const SizedBox(height: 12),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HoverOpenDropdown(
                  label: 'Employee',
                  hint: 'Select employee',
                  value: _selectedEmployee,
                  items: _employees,
                  onChanged: (value) {
                    setState(() => _selectedEmployee = value);
                  },
                ),
                const SizedBox(height: 12),
                _HoverOpenDropdown(
                  label: 'Project',
                  hint: 'Select project',
                  value: _selectedProject,
                  items: _projects,
                  onChanged: (value) {
                    setState(() => _selectedProject = value);
                  },
                ),
                const SizedBox(height: 12),
                _HoverOpenDropdown(
                  label: 'Task',
                  hint: 'Select task',
                  value: _selectedTask,
                  items: _tasks,
                  onChanged: (value) {
                    setState(() => _selectedTask = value);
                  },
                ),
                const Spacer(),
                SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text('Assign'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HoverOpenDropdown extends StatefulWidget {
  const _HoverOpenDropdown({
    required this.label,
    required this.hint,
    required this.items,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final List<String> items;
  final String? value;
  final ValueChanged<String> onChanged;

  @override
  State<_HoverOpenDropdown> createState() => _HoverOpenDropdownState();
}

class _HoverOpenDropdownState extends State<_HoverOpenDropdown> {
  final GlobalKey<PopupMenuButtonState<String>> _menuKey =
      GlobalKey<PopupMenuButtonState<String>>();
  bool _menuVisible = false;

  void _openFromHover() {
    if (_menuVisible) return;
    final state = _menuKey.currentState;
    if (state == null) return;

    _menuVisible = true;
    state.showButtonMenu();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: w500_14Poppins()),
        const SizedBox(height: 6),
        PopupMenuButton<String>(
          key: _menuKey,
          onOpened: () => _menuVisible = true,
          onCanceled: () => _menuVisible = false,
          onSelected: (value) {
            _menuVisible = false;
            widget.onChanged(value);
          },
          itemBuilder: (context) => widget.items
              .map(
                (item) => PopupMenuItem<String>(
                  value: item,
                  child: Text(item),
                ),
              )
              .toList(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFD1D5DB)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.value ?? widget.hint,
                    style: w400_14Poppins(
                      color: widget.value == null ? Colors.grey : Colors.black,
                    ),
                  ),
                ),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => _openFromHover(),
                  child: const Icon(
                    Icons.arrow_drop_down,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
