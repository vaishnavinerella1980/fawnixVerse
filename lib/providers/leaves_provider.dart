import 'package:flutter/material.dart';
import '../services/leaves_service.dart';

class LeavesProvider extends ChangeNotifier {
  bool isLoading = false;
  String? error;
  List<dynamic> leaves = [];

  Future<void> loadLeaves(String token) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      leaves = await LeavesService.fetchAdminLeaves(token);
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }
}
