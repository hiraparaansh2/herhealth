import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/loginscreen.dart';

class onbordingscreen extends StatefulWidget {
  const onbordingscreen({super.key});

  @override
  State<onbordingscreen> createState() => _onbordingscreenState();
}

class _onbordingscreenState extends State<onbordingscreen> {
  final PageController pageController = PageController();

  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.white,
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
                          color: colors.pink500,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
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
                          color: colors.pink700,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => loginscreen()),
                      );
                    },
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        color: colors.pink600,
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
                              color: colors.pink50,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  height: 210,
                                  width: 210,
                                  decoration: BoxDecoration(
                                    color: colors.pink100,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Icon(
                                  Icons.female_rounded,
                                  size: 145,
                                  color: colors.pink500,
                                ),
                                Positioned(
                                  top: 35,
                                  right: 55,
                                  child: Icon(
                                    Icons.favorite,
                                    size: 35,
                                    color: colors.pink400,
                                  ),
                                ),
                                Positioned(
                                  bottom: 45,
                                  left: 55,
                                  child: Icon(
                                    Icons.favorite,
                                    size: 25,
                                    color: colors.pink300,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),
                          Text(
                            'Your Health.\nYour Priority.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 29,
                              fontWeight: FontWeight.bold,
                              color: colors.pink700,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Take care of your health with\n'
                            'personalized healthcare services\n'
                            'designed especially for women.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: colors.pink900,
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
                              color: colors.pink50,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  height: 170,
                                  width: 170,
                                  decoration: BoxDecoration(
                                    color: colors.pink100,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Icon(
                                  Icons.medical_services_rounded,
                                  size: 100,
                                  color: colors.pink600,
                                ),
                                Positioned(
                                  top: 40,
                                  right: 35,
                                  child: Icon(
                                    Icons.favorite_rounded,
                                    size: 30,
                                    color: colors.pink400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 35),
                          Text(
                            'Find the Right Doctor.\nGet Better Care.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: colors.pink700,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Search trusted doctors,\n'
                            'explore their profiles and\n'
                            'choose the right care for you.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: colors.pink900,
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
                              color: colors.pink50,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  height: 170,
                                  width: 170,
                                  decoration: BoxDecoration(
                                    color: colors.pink100,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Icon(
                                  Icons.health_and_safety_rounded,
                                  size: 100,
                                  color: colors.pink600,
                                ),
                                Positioned(
                                  top: 35,
                                  left: 35,
                                  child: Icon(
                                    Icons.favorite_rounded,
                                    size: 30,
                                    color: colors.pink400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 35),
                          Text(
                            'Stay Healthy.\nStay Confident.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: colors.pink700,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Book appointments, connect with\n'
                            'doctors and manage your healthcare\n'
                            'all in one simple application.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: colors.pink900,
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
                          ? colors.pink600
                          : colors.pink200,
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
                          ? colors.pink600
                          : colors.pink200,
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
                          ? colors.pink600
                          : colors.pink200,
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
                        MaterialPageRoute(builder: (context) => loginscreen()),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.pink600,
                    foregroundColor: colors.white,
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
