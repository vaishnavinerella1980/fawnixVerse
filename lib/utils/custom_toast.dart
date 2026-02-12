import 'package:another_flushbar/flushbar.dart';
import 'package:attendance_portal/main.dart';
import 'package:flutter/material.dart';

class CustomToast {
  static Widget crossIcon = const Icon(Icons.close);

  static Future<dynamic> showSuccessToast({
    required String? msg,
    bool? isFavorite,
    String? title,
    Duration? duration,
  }) async {
    Flushbar? flush = Flushbar(
      title: title,
      message: msg.toString(),
      borderColor: Colors.green,
      messageColor: Colors.green,
      backgroundColor: Colors.white,
      duration: duration ?? const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      icon: const Icon(size: 24, Icons.check_circle, color: Colors.green),
      padding: const EdgeInsets.symmetric(horizontal: 17.0, vertical: 16.0),
    ); // <bool> is the type of the result passed to dismiss() and collected by show().then((result){})
    return _showToast(flush);
  }

  static Future<void> showWarningToast({
    @required String? msg,
    Duration? duration,
  }) async {
    Flushbar? flush = Flushbar(
      message: msg.toString(),
      backgroundColor: Colors.orange,
      duration: duration ?? const Duration(seconds: 1),
      margin: const EdgeInsets.all(15),
      borderRadius: const BorderRadius.all(Radius.circular(15)),
      icon: const Icon(
        Icons.info_outline_rounded,
        color: Colors.white,
        size: 40,
      ),
      padding: const EdgeInsets.all(15),
    );
    return _showToast(flush);
  }

  static Future<dynamic> showErrorToast({@required String? msg}) {
    Flushbar flush = Flushbar(
      message: msg.toString(),
      backgroundColor: Colors.white,
      messageColor: Colors.red,
      borderColor: Colors.red,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(15),
      borderRadius: const BorderRadius.all(Radius.circular(15)),
      icon: const Icon(Icons.error, color: Colors.red, size: 32),
      padding: const EdgeInsets.all(10),
    );
    return _showToast(flush);
  }

  static Future<void> showInfoToast({
    @required String? msg,
    Duration? duration,
  }) async {
    Flushbar flush = Flushbar(
      message: msg.toString(),
      messageColor: Colors.black,
      backgroundColor: Colors.white,
      duration: duration ?? const Duration(seconds: 1),
      margin: const EdgeInsets.all(15),
      borderRadius: const BorderRadius.all(Radius.circular(15)),
      padding: const EdgeInsets.all(15),
    );
    return _showToast(flush);
  }

  static Future<void> showDownloadToast({
    required String msg,
    VoidCallback? onTap,
  }) async {
    Flushbar flush = Flushbar(
      message: msg,
      messageColor: Colors.white,
      backgroundColor: Colors.green,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(15),
      borderRadius: const BorderRadius.all(Radius.circular(15)),
      mainButton: TextButton(
        onPressed: onTap,
        child: const Text("Open", style: TextStyle(color: Colors.white)),
      ),
      padding: const EdgeInsets.all(15),
    );
    return await _showToast(flush);
  }

  static dynamic _showToast(Flushbar flush) async {
    return await flush.show(navigationKey.currentContext!);
  }
}
