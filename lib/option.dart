import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/docsplashscreen.dart';
import 'package:herhealth/patient/loginscreen.dart';
import 'package:herhealth/patient/splashscreen.dart';

class option extends StatelessWidget {
  const option({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FB),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back,
                    size: 30,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              const Icon(
                Icons.favorite,
                size: 70,
                color: Colors.pink,
              ),

              const SizedBox(height: 8),

              const Text(
                "HerHealth",
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE91E63),
                ),
              ),

              const Text(
                "Care. Connect. Comfort.",
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF66707A),
                ),
              ),

              const SizedBox(height: 40),

              const Text(
                "Welcome to HerHealth",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF17202A),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Login as a Doctor or Patient to continue",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  color: Color(0xFF68717D),
                ),
              ),

              const SizedBox(height: 40),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Choose Your Role",
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF2F7),
                        borderRadius: BorderRadius.circular(22),

                        border: Border.all(
                          color: const Color(0xFFF8BBD0),
                        ),

                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x18000000),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Column(
                        children: [
                          // Doctor Icon
                          const CircleAvatar(
                            radius: 45,
                            backgroundColor: Color(0xFFFFDCE9),

                            child: Icon(
                              Icons.medical_services,
                              size: 45,
                              color: Color(0xFFE91E63),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // Doctor Text
                          const Text(
                            "I am a Doctor",
                            textAlign: TextAlign.center,

                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE91E63),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Doctor Login Button
                          SizedBox(
                            width: double.infinity,

                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const docsplashscreen(),
                                  ),
                                );
                              },

                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                const Color(0xFFE91E63),

                                side: const BorderSide(
                                  color: Color(0xFFE91E63),
                                ),

                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                              ),

                              child: const Text(
                                "Login as Doctor",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 15),

                  // ================= PATIENT CARD =================
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        // SAME COLOR AS DOCTOR CARD
                        color: const Color(0xFFFFF2F7),

                        borderRadius: BorderRadius.circular(22),

                        border: Border.all(
                          color: colors.pink400,
                        ),

                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x18000000),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Column(
                        children: [
                          // Patient Icon
                          const CircleAvatar(
                            radius: 45,

                            // SAME CIRCLE COLOR AS DOCTOR
                            backgroundColor: Color(0xFFFFDCE9),

                            child: Icon(
                              Icons.person,
                              size: 50,
                              color: Color(0xFFE91E63),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // Patient Text
                          const Text(
                            "I am a Patient",
                            textAlign: TextAlign.center,

                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE91E63),
                            ),
                          ),

                          const SizedBox(height: 10),

                          SizedBox(
                            width: double.infinity,

                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder: (context) => splashscreen(),
                                  ),
                                );
                              },

                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                const Color(0xFFE91E63),

                                side: const BorderSide(
                                  color: Color(0xFFE91E63),
                                ),

                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                              ),

                              child: const Text(
                                "Login as Patient",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Row(
                children: const [
                  Expanded(
                    child: Divider(),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 15,
                    ),

                    child: Text(
                      "OR",

                      style: TextStyle(
                        color: Color(0xFF68717D),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Expanded(
                    child: Divider(),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // ================= ADMIN LOGIN =================
              InkWell(
                borderRadius: BorderRadius.circular(18),

                onTap: () {
                  /*
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const AdminLoginScreen(),
                    ),
                  );
                  */
                },

                child: Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(18),

                    border: Border.all(
                      color: const Color(0xFFE0E0E0),
                    ),

                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x15000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),

                  child: const Row(
                    children: [
                      // Admin Icon
                      Icon(
                        Icons.admin_panel_settings_outlined,
                        size: 45,
                        color: Color(0xFF7E57C2),
                      ),

                      SizedBox(width: 18),

                      // Admin Information
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [
                            Text(
                              "Admin Login",

                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              "Secure login for admin users",

                              style: TextStyle(
                                color: Color(0xFF68717D),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Icon(
                        Icons.arrow_forward_ios,
                        color: Color(0xFF7E57C2),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
              const Row(
                mainAxisAlignment:
                MainAxisAlignment.center,

                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 20,
                    color: Color(0xFFE91E63),
                  ),

                  SizedBox(width: 8),

                  Text(
                    "Your data is secure with us",

                    style: TextStyle(
                      color: Color(0xFF68717D),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}