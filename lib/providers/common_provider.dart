import 'dart:convert';
import 'package:attendance_portal/model/getallbranches.dart';
import 'package:attendance_portal/ui/home_screen.dart';
import 'package:attendance_portal/ui/login_screen.dart';
import 'package:attendance_portal/ui/otp_verification.dart';
import 'package:attendance_portal/utils/custom_toast.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CommonProvider extends ChangeNotifier {
  // ================= API CONFIG =================
  static const String baseUrl = 'http://172.105.35.217/api';

  final TextEditingController employeeCodeController = TextEditingController();

  bool _isLoading = false;
  bool _disposed = false;

  bool get isLoading => _isLoading;

  // ================= SAFE NOTIFY =================
  void safeNotify() {
    if (!_disposed) notifyListeners();
  }

  void setLoading(bool val) {
    _isLoading = val;
    safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    employeeCodeController.dispose();
    super.dispose();
  }

  String _accessToken = '';
  String? _userRole;
  String? _empCode;
  String? _empEmail;
  String? _empFullName;
  bool _isLoggingOut = false;

  String get accessToken => _accessToken;
  String get userRole => _userRole ?? '';
  String get empCode => _empCode ?? '';
  String get empEmail => _empEmail ?? '';
  String get empFullName => _empFullName ?? '';

  void setAccessToken(String token) {
    _accessToken = token;
    notifyListeners();
  }

  Future<void> saveTokens(String accessToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', accessToken);
  }

  // 🔥 ADD THIS METHOD TO LOAD TOKEN ON APP START
  Future<void> loadTokenFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    _empCode = prefs.getString('emp_code');
    _empEmail = prefs.getString('emp_email');
    _empFullName = prefs.getString('emp_full_name');
    _userRole = prefs.getString('userRole');
    if (token != null && token.isNotEmpty) {
      _accessToken = token;
      debugPrint('✅ Token loaded from storage');
      notifyListeners();
    } else {
      debugPrint('❌ No token found in storage');
    }
  }

  Future<void> ensureTokenLoaded() async {
    if (_accessToken.isNotEmpty) return;
    await loadTokenFromStorage();
  }

  // ================= REQUEST OTP =================
  Future<void> signIn(String empCode, BuildContext context) async {
    if (empCode.isEmpty) {
      CustomToast.showErrorToast(msg: 'Employee code required');
      return;
    }

    setLoading(true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/request-otp'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'emp_code': empCode}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          CustomToast.showSuccessToast(msg: data['message']);
          if (!context.mounted) return;

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OtpVerificationScreen(empCode: empCode),
            ),
          );
        } else {
          CustomToast.showErrorToast(msg: data['message']);
        }
      } else {
        CustomToast.showErrorToast(msg: 'Server error');
      }
    } catch (e) {
      CustomToast.showErrorToast(msg: 'Network error');
    } finally {
      setLoading(false);
    }
  }

  // ================= VERIFY OTP =================
  Future<void> verifyOtpLogin(
    String empCode,
    String otp,
    BuildContext context,
  ) async {
    setLoading(true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/verify-otp'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'emp_code': empCode, 'otp': otp}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint("✅ OTP verification response: ${response.body}");

        String token = data['access_token'] ?? '';
        if (token.isEmpty) {
          CustomToast.showErrorToast(msg: 'Invalid login response');
          return;
        }

        final resolvedEmpCode =
            _extractFieldValue(
              data,
              const ['emp_code', 'employee_code', 'code'],
            ) ??
            empCode;
        final resolvedEmpName =
            _extractFieldValue(
              data,
              const ['emp_full_name', 'full_name', 'name'],
            ) ??
            '';
        final resolvedEmpEmail =
            _extractFieldValue(data, const ['emp_email', 'email']) ?? '';
        final resolvedRole =
            _extractFieldValue(data, const ['role', 'user_role']) ?? 'employee';

        _empCode = resolvedEmpCode;
        _empFullName = resolvedEmpName;
        _empEmail = resolvedEmpEmail;
        _userRole = resolvedRole;

        // 🔥 CRITICAL FIX: Set the token in the provider FIRST
        setAccessToken(token);
        debugPrint("✅ Token set in provider: ${token.substring(0, 20)}...");

        // Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', token);
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('emp_code', resolvedEmpCode);
        await prefs.setString('emp_full_name', resolvedEmpName);
        await prefs.setString('emp_email', resolvedEmpEmail);
        await prefs.setString('userRole', resolvedRole);
        debugPrint("✅ Token saved to SharedPreferences");

        if (!context.mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
          (_) => false,
        );
      } else {
        String errorMessage = 'Invalid OTP';
        try {
          final data = jsonDecode(response.body);
          final serverMessage = data is Map<String, dynamic>
              ? data['message']?.toString()
              : null;
          if (serverMessage != null && serverMessage.trim().isNotEmpty) {
            final normalized = serverMessage.toLowerCase();
            if (normalized.contains('otp') &&
                (normalized.contains('invalid') ||
                    normalized.contains('incorrect') ||
                    normalized.contains('expired'))) {
              errorMessage = 'Invalid OTP';
            } else {
              errorMessage = serverMessage;
            }
          }
        } catch (_) {}

        CustomToast.showErrorToast(msg: errorMessage);
      }
    } catch (e) {
      debugPrint("❌ Verify OTP error: $e");
      CustomToast.showErrorToast(msg: 'Network error');
    } finally {
      setLoading(false);
    }
  }

  Future<bool> refreshAccessToken(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refreshToken');
    if (refreshToken == null || refreshToken.isEmpty) {
      print("⚠️ No refresh token found in SharedPreferences.");
      return false;
    }
    const url = '$baseUrl/api/auth/refresh-token';
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({'refreshToken': refreshToken});
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: body,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("🔄 Token refresh response: $data");
        final newAccessToken =
            data['tokens']?['accessToken'] ?? data['accessToken'];
        final newRefreshToken =
            data['tokens']?['refreshToken'] ?? data['refreshToken'];
        print("New access token: $newAccessToken");
        print("New refresh token: $newRefreshToken");
        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          await prefs.setString('access_token', newAccessToken);
          setAccessToken(newAccessToken);
        } else {
          print("⚠️ Access token missing or empty in refresh response");
          logout(context);
          return false;
        }
        if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
          await prefs.setString('refreshToken', newRefreshToken);
        }
        print("✅ Access token refreshed successfully.");
        return true;
      } else {
        print(
          "❌ Failed to refresh token: ${response.statusCode} ${response.body}",
        );
        logout(context);
        return false;
      }
    } catch (e) {
      print("🔥 Error during token refresh: $e");
      logout(context);
      return false;
    }
  }

  // ================= BRANCHES =================
  GetAllBranches? _branchData;
  List<BranchModel> get branchList => _branchData?.data ?? [];

  Future<void> getBranches(BuildContext context) async {
    if (_isLoading) return;

    if (_accessToken.isEmpty) {
      debugPrint('❌ Token is empty in getBranches');
      CustomToast.showErrorToast(msg: 'Session expired. Login again.');
      return;
    }

    setLoading(true);

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/branches'),
        headers: {
          'Authorization': 'Bearer $_accessToken',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true', // 🔥 Add this for ngrok
        },
      );

      if (response.statusCode == 200) {
        _branchData = GetAllBranches.fromJson(jsonDecode(response.body));
        debugPrint('✅ Branches loaded: ${branchList.length}');
      } else {
        debugPrint('❌ Branches error: ${response.statusCode}');
        CustomToast.showErrorToast(msg: 'Failed to load branches');
      }
    } catch (e) {
      debugPrint('❌ Branches exception: $e');
      CustomToast.showErrorToast(msg: 'Network error');
    } finally {
      setLoading(false);
    }
  }

  Future<void> logout(BuildContext context) async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessToken');
    await prefs.remove('access_token');
    await prefs.remove('refreshToken');
    await prefs.remove('user_name');
    await prefs.remove('user_id');
    await prefs.remove('mobile_number');
    await prefs.remove('isLoggedIn');
    await prefs.remove('userRole'); // ✅ Clear user role
    await prefs.remove('emp_code');
    await prefs.remove('emp_full_name');
    await prefs.remove('emp_email');

    _accessToken = '';
    _userRole = null; // ✅ Clear role from provider
    _empCode = null;
    _empFullName = null;
    _empEmail = null;

    notifyListeners();

    await CustomToast.showSuccessToast(msg: "Logged out successfully");

    // Delay ensures toast is visible before navigating away
    Future.delayed(const Duration(milliseconds: 500), () {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    });

    _isLoggingOut = false;
  }

  String? _extractFieldValue(Map<String, dynamic> payload, List<String> keys) {
    final normalizedKeys = keys.map((k) => k.toLowerCase()).toSet();

    String? search(dynamic node) {
      if (node is Map<String, dynamic>) {
        for (final entry in node.entries) {
          final key = entry.key.toLowerCase();
          final value = entry.value;

          if (normalizedKeys.contains(key)) {
            final text = value?.toString().trim();
            if (text != null && text.isNotEmpty) return text;
          }

          final nestedValue = search(value);
          if (nestedValue != null) return nestedValue;
        }
      } else if (node is List) {
        for (final item in node) {
          final nestedValue = search(item);
          if (nestedValue != null) return nestedValue;
        }
      }
      return null;
    }

    return search(payload);
  }
}
