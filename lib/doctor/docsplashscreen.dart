import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/doconbordingscreen.dart';
import 'package:herhealth/doctor/dochomepage.dart';
import 'package:herhealth/services/session.dart';

class docsplashscreen extends StatefulWidget {
  const docsplashscreen({super.key});

  @override
  State<docsplashscreen> createState() => _docsplashscreenState();
}

class _docsplashscreenState extends State<docsplashscreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Only a logged-in DOCTOR may enter the doctor home (the role comes from the backend)
    bool isLoggedIn = Session.isDoctor;
    
    if (!mounted) return;
    
    if (isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const dochomepage()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const doconbordingscreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 95,
                width: 95,
                decoration: BoxDecoration(
                  color: colors.lightBlue100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.lightBlue300,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.local_hospital,
                    size: 48,
                    color: colors.lightBlue700,
                  ),
                ),
              ),

              const SizedBox(height: 28),
              Text(
                "HerHealth",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: colors.lightBlue700,
                  letterSpacing: 0.5,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Care • Consult • Connect",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colors.lightBlue800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 55),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 4,
                    width: 25,
                    decoration: BoxDecoration(
                      color: colors.lightBlue700,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    height: 5,
                    width: 5,
                    decoration: BoxDecoration(
                      color: colors.lightBlue300,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    height: 5,
                    width: 5,
                    decoration: BoxDecoration(
                      color: colors.lightBlue300,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}