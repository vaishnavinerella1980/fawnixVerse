
import 'package:attendance_portal/providers/common_provider.dart';
import 'package:attendance_portal/ui/otp_verification.dart';
import 'package:attendance_portal/utils/app_colors.dart';
import 'package:attendance_portal/utils/app_fonts.dart';
import 'package:attendance_portal/utils/common_textformfield.dart';
import 'package:attendance_portal/utils/images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController employeeCodeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<CommonProvider>(
        builder: (context, commonProvider, child) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    /// ---------------- LOGO ----------------
                    SizedBox(
                      height: 96.h,
                      width: 96.w,
                      child: Image.asset(AppImages.applogo),
                    ),

                    const SizedBox(height: 32),

                    /// ---------------- TITLE ----------------
                    Text("Welcome", style: w600_16Poppins()),
                    const SizedBox(height: 4),
                    Text(
                      "Sign in with your employee code",
                      style: w400_14Poppins(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 32),

                    /// ---------------- INPUT ----------------
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Employee Code", style: w500_14Poppins()),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 44,
                      child: CommonTextFormField(
                        hintText: "Enter your employee code",
                        controller: employeeCodeController,
                        labelStyle: w400_14Poppins(),
                        hintStyle: w400_14Poppins(color: Colors.grey),
                        borderColor: Colors.grey.shade300,
                      ),
                    ),

                    const SizedBox(height: 32),

                    /// ---------------- ACTION ----------------
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Appcolors.buttonColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          if (employeeCodeController.text.trim().isEmpty) {
                            return;
                          }
                          commonProvider.signIn(
                            employeeCodeController.text.trim(),
                            context,
                          );
                        },
                        child: Text(
                          'Continue',
                          style: w500_14Poppins(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
