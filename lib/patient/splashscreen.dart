import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/onbordingscreen.dart';
import 'package:herhealth/patient/homepage.dart';
import 'package:herhealth/services/session.dart';

class splashscreen extends StatefulWidget {
  const splashscreen({super.key});

  @override
  State<splashscreen> createState() => _splashscreenState();
}

class _splashscreenState extends State<splashscreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Adding the delay
    await Future.delayed(const Duration(seconds: 3));
    
    if (!mounted) return;

    // Checking SharedPreferences through helper
    // Only a logged-in PATIENT may enter the patient home (the role comes from the backend)
    bool isLoggedIn = Session.isPatient;

    if (isLoggedIn) {
      // User is already logged in, navigate to Home Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const homepage()),
      );
    } else {
      // User is NOT logged in, navigate to Onboarding/Login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const onbordingscreen()),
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
                  color: colors.pink100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.pink300,
                    width: 2,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.local_hospital,
                    size: 48,
                    color: colors.pink700,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                "HerHealth",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: colors.pink700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Care • Consult • Connect",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colors.pink800,
                  letterSpacing: 0.8,
                ),
              ),
              SizedBox(height: 55),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Container(
                    height: 4,
                    width: 25,
                    decoration: BoxDecoration(
                      color: colors.pink700,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  SizedBox(width: 12),
                  Container(
                    height: 5,
                    width: 5,
                    decoration: const BoxDecoration(
                      color: colors.pink300,
                      shape: BoxShape.circle,
                    ),
                  ),

                  SizedBox(width: 12),

                  Container(
                    height: 5,
                    width: 5,
                    decoration: const BoxDecoration(
                      color: colors.pink300,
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