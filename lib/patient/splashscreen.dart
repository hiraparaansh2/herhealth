import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/onbordingscreen.dart';

class splashscreen extends StatefulWidget {
  const splashscreen({super.key});

  @override
  State<splashscreen> createState() => _splashscreenState();
}

class _splashscreenState extends State<splashscreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => onbordingscreen(),
        ),
      );
    });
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

              // Doctor Icon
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
                "DocHealth",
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