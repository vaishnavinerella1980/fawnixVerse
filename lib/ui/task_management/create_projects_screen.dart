import 'package:attendance_portal/utils/app_fonts.dart';
import 'package:flutter/material.dart';

class CreateProjectsScreen extends StatelessWidget {
  const CreateProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Create Projects', style: w600_16Poppins()),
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
            child: const Center(
              child: Text('Create projects module UI goes here'),
            ),
          ),
        ),
      ],
    );
  }
}
