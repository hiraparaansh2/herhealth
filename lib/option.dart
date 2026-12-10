import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/docsplashscreen.dart';
import 'package:herhealth/patient/splashscreen.dart';
import 'package:herhealth/services/api_error.dart';
import 'package:herhealth/services/user_api.dart';
import 'package:herhealth/utils/shared_prefs_helper.dart';

class option extends StatefulWidget {
  const option({super.key});

  @override
  State<option> createState() => _optionState();
}

class _optionState extends State<option> {
  bool _isLoading = true;

  /// Shown above the role chooser, e.g. why the user was signed out.
  String? _message;

  @override
  void initState() {
    super.initState();
    _checkRoleAndNavigate();
  }

  /// Routes a returning user by the role the BACKEND reports (an admin may have changed it),
  /// falling back to the saved role only when the backend cannot be reached.
  Future<void> _checkRoleAndNavigate() async {
    // currentUser is null until Firebase has restored the persisted session; wait for that.
    final User? user = await FirebaseAuth.instance.authStateChanges().first;

    if (user == null) {
      // Stale local session without a Firebase sign-in: drop it so splash screens don't skip the login.
      if (await SharedPrefsHelper.isLoggedIn()) await SharedPrefsHelper.clearSession();
      _showChooser();
      return;
    }

    String? role;
    try {
      final me = await UserApi.me();
      role = me.role.toLowerCase(); // PATIENT | DOCTOR | ADMIN -> saved-role spelling
      await SharedPrefsHelper.saveRole(role);
    } catch (e) {
      final status = apiErrorStatus(e);
      if (status == null || status >= 500) {
        // Backend unreachable or failing: use the role saved at the last login.
        role = (await SharedPrefsHelper.isLoggedIn()) ? await SharedPrefsHelper.getRole() : null;
      } else {
        // 403 suspended, 404 no backend account, 401 session no longer valid, ...:
        // sign out and let the user log in again (the login flow creates/refreshes the account).
        await FirebaseAuth.instance.signOut();
        await SharedPrefsHelper.clearSession();
        _showChooser(status == 403 ? apiErrorMessage(e) : 'Please log in again.');
        return;
      }
    }

    if (!mounted) return;
    if (role == 'admin') {
      // Admins use the separate admin panel app.
      await FirebaseAuth.instance.signOut();
      await SharedPrefsHelper.clearSession();
      _showChooser('Admin accounts sign in to the HerHealth admin panel, not the app.');
      return;
    }
    final Widget? next = switch (role) {
      'doctor' => const docsplashscreen(),
      'patient' => const splashscreen(),
      _ => null,
    };
    if (next == null) {
      _showChooser();
      return;
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => next));
  }

  void _showChooser([String? message]) {
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _message = message;
    });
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
                "Login as a Doctor or Patient to continue\n(Admins: use either login)",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14, // Reduced from 16
                  color: Color(0xFF68717D),
                ),
              ),

              const SizedBox(height: 40),

              if (_message != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE57373)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Color(0xFFC62828)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _message!,
                          style: const TextStyle(color: Color(0xFFC62828), fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ),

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
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}