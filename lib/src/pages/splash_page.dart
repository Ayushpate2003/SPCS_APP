import 'dart:core';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_healthcare_app/src/theme/light_color.dart';
import 'package:flutter_healthcare_app/src/theme/text_styles.dart';
import 'package:flutter_healthcare_app/src/theme/extention.dart';
import '../viewModel/supabase_auth_view_model.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'doctor/doctor_home_Page.dart';
import 'delivery/delivery_page.dart';
import 'user/home_Page.dart';
import 'package:flutter_healthcare_app/src/pages/bottomNavigation/dashboard_screen.dart';
import 'package:flutter_healthcare_app/src/pages/bottomNavigation/doctor_dashboard_screen.dart';

class SplashPage extends StatefulWidget {
  SplashPage({Key? key}) : super(key: key);

  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    _checkLoginStatus();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/doctor_face.jpg"),
                fit: BoxFit.fill,
              ),
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: .6,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [
                        Color(0xFF003366), // Deep Navy Blue
                        ColorResources.themered.withValues(alpha: 0.8)
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      tileMode: TileMode.mirror,
                      stops: [.5, 6]),
                ),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                flex: 2,
                child: SizedBox(),
              ),
              Image.asset(
                "assets/spcs_logo.png",
                height: 150,
              ),
              Text(
                "SPCS",
                style: TextStyles.h1Style.white.copyWith(fontSize: 40, letterSpacing: 2),
              ),
              Expanded(
                flex: 7,
                child: SizedBox(),
              ),
            ],
          ).alignTopCenter,
        ],
      ),
    );
  }

  Future<void> _checkLoginStatus() async {
    // Add a small delay for provider availability in test environment
    await Future.delayed(Duration(milliseconds: 100));
    if (!mounted) return;
    
    try {
      final authViewModel = Provider.of<SupabaseAuthViewModel>(context, listen: false);

      // Add a delay to show the splash screen
      await Future.delayed(Duration(seconds: 2));

      if (!mounted) return;

      if (authViewModel.isAuthenticated) {
        // User is logged in - route based on role
        if (authViewModel.userRole == 'Doctor') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DoctorDashboardScreen()),
          );
        } else if (authViewModel.userRole == 'Delivery' || authViewModel.userRole == 'Driver') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DeliveryHomePage()),
          );
        } else {
          // Default to Patient Dashboard (DashboardScreen)
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DashboardScreen()),
          );
        }
      } else {
        // Not logged in
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginPage()),
        );
      }
    } catch (e) {
      if (!mounted) return;
      // Fallback in case of error (e.g., Provider not found in some tests)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    }
  }
}
