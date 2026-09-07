import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/docloginscreen.dart';

class doconbordingscreen extends StatefulWidget {
  const doconbordingscreen({super.key});

  @override
  State<doconbordingscreen> createState() => _doconbordingscreenState();
}

class _doconbordingscreenState extends State<doconbordingscreen> {
  final PageController pageController = PageController();

  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 42,
                        width: 42,
                        decoration: BoxDecoration(
                          color: colors.lightBlue700,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.local_hospital_rounded,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'HerHealth',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: colors.lightBlue800,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => docloginscreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        color: colors.lightBlue700,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: PageView(
                  controller: pageController,
                  onPageChanged: (index) {
                    setState(() {
                      currentIndex = index;
                    });
                  },
                  children: [
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 25),
                          Container(
                            height: 310,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: colors.lightBlue50,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  height: 210,
                                  width: 210,
                                  decoration: BoxDecoration(
                                    color: colors.lightBlue100,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Icon(
                                  Icons.medical_services_rounded,
                                  size: 135,
                                  color: colors.lightBlue700,
                                ),
                                Positioned(
                                  top: 35,
                                  right: 55,
                                  child: Icon(
                                    Icons.favorite_rounded,
                                    size: 35,
                                    color: colors.lightBlue400,
                                  ),
                                ),
                                Positioned(
                                  bottom: 45,
                                  left: 55,
                                  child: Icon(
                                    Icons.favorite_rounded,
                                    size: 25,
                                    color: colors.lightBlue300,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),
                          Text(
                            'Better Care.\nBetter Connections.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: colors.lightBlue800,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Manage your appointments,\n'
                            'connect with patients and\n'
                            'provide the best care.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: colors.lightBlue900,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 50),
                          Container(
                            height: 250,
                            width: 250,
                            decoration: BoxDecoration(
                              color: colors.lightBlue50,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  height: 170,
                                  width: 170,
                                  decoration: BoxDecoration(
                                    color: colors.lightBlue100,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Icon(
                                  Icons.calendar_month_rounded,
                                  size: 100,
                                  color: colors.lightBlue700,
                                ),
                                Positioned(
                                  top: 40,
                                  right: 35,
                                  child: Icon(
                                    Icons.favorite_rounded,
                                    size: 30,
                                    color: colors.lightBlue400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 35),
                          Text(
                            'Easy Appointments.\nEasy Management.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: colors.lightBlue800,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'View your appointments,\n'
                            'manage your schedule and\n'
                            'save valuable time.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: colors.lightBlue900,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 50),
                          Container(
                            height: 250,
                            width: 250,
                            decoration: BoxDecoration(
                              color: colors.lightBlue50,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  height: 170,
                                  width: 170,
                                  decoration: BoxDecoration(
                                    color: colors.lightBlue100,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Icon(
                                  Icons.people_alt_rounded,
                                  size: 100,
                                  color: colors.lightBlue700,
                                ),
                                Positioned(
                                  top: 35,
                                  left: 35,
                                  child: Icon(
                                    Icons.favorite_rounded,
                                    size: 30,
                                    color: colors.lightBlue400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 35),
                          Text(
                            'Connect With\nYour Patients.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: colors.lightBlue800,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Stay connected with patients,\n'
                            'share important information\n'
                            'and provide better healthcare.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: colors.lightBlue900,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 8,
                    width: currentIndex == 0 ? 25 : 8,
                    decoration: BoxDecoration(
                      color: currentIndex == 0
                          ? colors.lightBlue700
                          : colors.lightBlue200,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 8,
                    width: currentIndex == 1 ? 25 : 8,
                    decoration: BoxDecoration(
                      color: currentIndex == 1
                          ? colors.lightBlue700
                          : colors.lightBlue200,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 8,
                    width: currentIndex == 2 ? 25 : 8,
                    decoration: BoxDecoration(
                      color: currentIndex == 2
                          ? colors.lightBlue700
                          : colors.lightBlue200,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    if (currentIndex < 2) {
                      pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => docloginscreen(),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.lightBlue700,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    currentIndex == 2 ? 'Get Started' : 'Next',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
