
import 'dart:async';

import 'package:attendance_portal/providers/common_provider.dart';
import 'package:attendance_portal/utils/app_colors.dart';
import 'package:attendance_portal/utils/app_fonts.dart';
import 'package:attendance_portal/utils/custom_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

class OtpVerificationScreen extends StatefulWidget {
  OtpVerificationScreen({super.key, this.empCode});
  String? empCode;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  String otp = '';
  final formKey = GlobalKey<FormState>();
  final TextEditingController _pinPutcontroller = TextEditingController();
  bool _isButtonEnabled = true;
  bool _autoSubmitTriggered = false;
  bool showTimer = false;
  int _remainingSeconds = 0;
  Timer? _countdownTimer;
  bool hasResent = false;

  void startResendTimer() {
    setState(() {
      hasResent = true;
      _remainingSeconds = 30;
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds == 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
        });
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  void _onTextChanged() {
    setState(() {
      _isButtonEnabled = _pinPutcontroller.text.isNotEmpty;
      if (_pinPutcontroller.text.length < 6) {
        _autoSubmitTriggered = false;
      }
    });
  }

  Future<void> _submitOtp(CommonProvider commonProvider) async {
    final enteredOtp = _pinPutcontroller.text.trim();
    if (enteredOtp.length != 6) {
      CustomToast.showErrorToast(msg: "Please enter a valid OTP");
      return;
    }
    if (commonProvider.isLoading) return;

    await commonProvider.verifyOtpLogin(
      widget.empCode ?? '',
      enteredOtp,
      context,
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pinPutcontroller.removeListener(_onTextChanged);
    _pinPutcontroller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _pinPutcontroller.addListener(_onTextChanged);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text("Verification", style: w500_14Poppins(color: Colors.black)),
      ),
      body: Consumer<CommonProvider>(
        builder: (context, commonProvider, child) {
          return Form(
            key: formKey,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      /// ---------------- TITLE ----------------
                      Text("Enter the code", style: w600_16Poppins()),
                      const SizedBox(height: 4),
                      Text(
                        "We’ve sent a 6-digit verification code to your phone",
                        style: w400_14Poppins(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 32),

                      /// ---------------- PIN INPUT ----------------
                      Pinput(
                        controller: _pinPutcontroller,
                        length: 6,
                        enabled: !commonProvider.isLoading,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        defaultPinTheme: PinTheme(
                          width: 44,
                          height: 52,
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                        ),
                        focusedPinTheme: PinTheme(
                          width: 44,
                          height: 52,
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Appcolors.buttonColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                        onChanged: (pin) {
                          setState(() {
                            otp = pin;
                          });
                        },
                        onCompleted: (_) async {
                          if (_autoSubmitTriggered || commonProvider.isLoading) {
                            return;
                          }
                          _autoSubmitTriggered = true;
                          await _submitOtp(commonProvider);
                        },
                      ),

                      const SizedBox(height: 12),

                      if (commonProvider.isLoading) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Verifying...",
                              style: w500_14Poppins(
                                color: Appcolors.buttonColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],

                      /// ---------------- RESEND ----------------
                      if (_remainingSeconds > 0)
                        Text(
                          "Resend code in $_remainingSeconds sec",
                          style: w400_14Poppins(color: Colors.grey),
                        )
                      else
                        TextButton(
                          onPressed: () {
                            startResendTimer();
                          },
                          child: Text(
                            "Resend code",
                            style: w500_14Poppins(color: Appcolors.buttonColor),
                          ),
                        ),

                      const SizedBox(height: 32),

                      /// ---------------- VERIFY BUTTON ----------------
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: commonProvider.isLoading || !_isButtonEnabled
                              ? null
                              : () => _submitOtp(commonProvider),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Appcolors.buttonColor,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: commonProvider.isLoading
                              ? Text(
                                  'Verifying...',
                                  style: w500_14Poppins(color: Colors.white),
                                )
                              : Text(
                                  'Verify',
                                  style: w500_14Poppins(color: Colors.white),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
