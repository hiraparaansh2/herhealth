import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/docsplashscreen.dart';
import 'package:herhealth/patient/splashscreen.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';

class option extends StatefulWidget {
  const option({super.key});

  @override
  State<option> createState() => _optionState();
}

class _optionState extends State<option> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkRoleAndNavigate();
  }

  // Asks the backend who is logged in (see services/session.dart) and opens the
  // right side of the app. The role is never taken from the phone alone.
  Future<void> _checkRoleAndNavigate() async {
    final String? role = await Session.restore();

    if (!mounted) return;

    if (role == 'DOCTOR') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const docsplashscreen()),
      );
      return;
    }
    if (role == 'USER') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const splashscreen()),
      );
      return;
    }

    // Not logged in: show the role choice
    setState(() {
      _isLoading = false;
    });
  }

  // Lets you point the app at the computer that runs the backend (for testing on real phones)
  Future<void> _editServerAddress() async {
    final controller = TextEditingController(text: ApiService.serverUrl);
    final String? value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Server address'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Address of the HerHealth backend. On a real phone use the computer\'s Wi-Fi address, for example http://192.168.1.10:8080',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'http://192.168.1.10:8080'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, ''), child: const Text('Use default')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
        ],
      ),
    );
    if (value == null) return;
    await ApiService.setServerUrl(value);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFF8FB),
        body: Center(
          child: CircularProgressIndicator(color: Colors.pink),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FB),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(height: 30),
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
                  fontSize: 32, // Reduced from 42
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFE91E63),
                  letterSpacing: 1.2,
                ),
              ),

              const Text(
                "Care. Connect. Comfort.",
                style: TextStyle(
                  fontSize: 14, // Reduced from 16
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF66707A),
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 40),

              const Text(
                "Welcome to HerHealth",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22, // Reduced from 26
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF17202A),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Login as a Doctor or Patient to continue",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14, // Reduced from 16
                  color: Color(0xFF68717D),
                ),
              ),

              const SizedBox(height: 40),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Choose Your Role",
                  style: TextStyle(
                    fontSize: 18, // Reduced from 22
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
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
                          const Text(
                            "I am a Doctor",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16, // Reduced from 18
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
                                style: TextStyle(
                                  fontSize: 13, // Reduced from 14
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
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
                          const CircleAvatar(
                            radius: 45,
                            backgroundColor: Color(0xFFFFDCE9),

                            child: Icon(
                              Icons.person,
                              size: 50,
                              color: Color(0xFFE91E63),
                            ),
                          ),

                          const SizedBox(height: 15),
                          const Text(
                            "I am a Patient",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16, // Reduced from 18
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
                                    builder: (context) => const splashscreen(),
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
                                style: TextStyle(
                                  fontSize: 13, // Reduced from 14
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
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
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _editServerAddress,
                icon: const Icon(Icons.dns_outlined, size: 16, color: Color(0xFF68717D)),
                label: Text(
                  'Server: ${ApiService.serverUrl}',
                  style: const TextStyle(color: Color(0xFF68717D), fontSize: 12),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
