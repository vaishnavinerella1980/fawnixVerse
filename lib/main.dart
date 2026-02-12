import 'package:attendance_portal/providers/common_provider.dart';
import 'package:attendance_portal/providers/get_employee_provider.dart';
import 'package:attendance_portal/ui/home_screen.dart';
import 'package:attendance_portal/ui/login_screen.dart';
import 'package:attendance_portal/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GlobalKey<NavigatorState> navigationKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> _checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    // Optional splash delay
    await Future.delayed(const Duration(seconds: 2));

    return token != null && token.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<CommonProvider>(
            create: (context) => CommonProvider(),
          ),
          ChangeNotifierProvider<GetEmployeeProvider>(
            create: (context) => GetEmployeeProvider(),
          ),
        ],
        child: MaterialApp(
          navigatorKey: navigationKey,
          debugShowCheckedModeBanner: false,
          title: 'Attendance Portal',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            textTheme: GoogleFonts.poppinsTextTheme(),
            fontFamily: GoogleFonts.poppins().fontFamily,
            scaffoldBackgroundColor: Appcolors.appBackground,
            appBarTheme: const AppBarTheme(
              backgroundColor: Appcolors.appBarBackground,
              foregroundColor: Colors.black87,
              elevation: 0,
            ),
          ),
          home: FutureBuilder<bool>(
            future: _checkLogin(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasData && snapshot.data == true) {
                return const HomeScreen();
              } else {
                return const LoginScreen();
              }
            },
          ),
        ),
      ),
    );
  }
}
