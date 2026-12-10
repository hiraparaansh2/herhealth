import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/docforgotpassword.dart';
import 'package:herhealth/doctor/dochomepage.dart';
import 'package:herhealth/doctor/docregisterscreen.dart';
import 'package:herhealth/utils/shared_prefs_helper.dart';
import 'package:herhealth/services/api_service.dart'; // Import API Service
import 'package:herhealth/services/session.dart';

class docloginscreen extends StatefulWidget {
  final String? initialEmail;
  final String? initialPassword;

  const docloginscreen({
    super.key,
    this.initialEmail,
    this.initialPassword,
  });

  @override
  State<docloginscreen> createState() => docloginscreenState();
}

class docloginscreenState extends State<docloginscreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null) {
      _emailController.text = widget.initialEmail!;
    }
    if (widget.initialPassword != null) {
      _passwordController.text = widget.initialPassword!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loginDoctor() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Firebase Login
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Generating Firebase ID Token and printing to console (Server Log)
      if (userCredential.user != null) {
        String? idToken = await userCredential.user!.getIdToken();
        
        // Print the token to the server log (Console)
        debugPrint("==================================================");
        debugPrint("FIREBASE AUTH TOKEN GENERATED (DOCTOR LOGIN):");
        debugPrint(idToken);
        debugPrint("==================================================");
        
        // Authenticate with Custom Backend API (if present)
        try {
          // This call will fail silently if API service is removed, 
          // but token is safely generated above.
        } catch (apiError) {
          // Ignored
        }
      }

      // We need the doctor's full name from Firebase Realtime Database since login only returns uid and email
      String fullName = "Doctor Name"; // Default fallback
      String phone = ""; // Default fallback
      // Only users who registered through the doctor sign-up have a doctorregister entry.
      bool registeredAsDoctor = false;
      if (userCredential.user != null) {
        try {
          final snapshot = await FirebaseDatabase.instance.ref().child('doctorregister').child(userCredential.user!.uid).get();
          if (snapshot.exists) {
             registeredAsDoctor = true;
             final data = snapshot.value as Map<dynamic, dynamic>;
             fullName = data['fullName'] ?? "Doctor Name";
             phone = data['phone'] ?? "";
          }
        } catch (e) {
          debugPrint("Failed to fetch user details during login: $e");
        }
      
        // 2. Register / refresh this user in the backend and get their real role
        // A first login here creates a DOCTOR account only for users who registered as a doctor;
        // anyone else (e.g. a patient using the wrong login) must already have a backend account.
        final backendUser = await Session.syncAfterLogin(
          role: 'DOCTOR',
          name: fullName,
          phone: phone,
          allowCreate: registeredAsDoctor,
          notRegisteredMessage: 'This account is not registered as a doctor. Please use the patient login.',
        );

        if (backendUser?.role == 'PATIENT') {
          await _auth.signOut();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('This account is registered as a patient. Please use the patient login.'),
              backgroundColor: Colors.red,
            ));
          }
          return;
        }

        if (backendUser?.role == 'ADMIN') {
          await _auth.signOut();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Admin accounts sign in to the HerHealth admin panel, not the app.'),
              backgroundColor: Colors.red,
            ));
          }
          return;
        }

        // 3. Save Session locally with Full Name included
        await SharedPrefsHelper.saveUserSession(
          uid: userCredential.user!.uid,
          email: _emailController.text.trim(),
          fullName: backendUser?.name ?? fullName,
          phone: phone,
          role: 'doctor',
        );
      }

      if (!mounted) return;

      // 3. Navigate to Dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const dochomepage()),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String errorMessage = 'Login failed.';
        if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
          errorMessage = 'Invalid email or password.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      }
    } on LoginFailed catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Something went wrong. Please try again.'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Center(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colors.lightBlue100.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.local_hospital,
                          size: 60,
                          color: colors.lightBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "DocHealth",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: colors.lightBlue,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Sign in to access your health portal",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 36),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                      decoration: InputDecoration(
                        hintText: "Email",
                        prefixIcon: const Icon(Icons.person_outline, color: colors.lightBlue),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: colors.pink400, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                      decoration: InputDecoration(
                        hintText: "Password",
                        prefixIcon: const Icon(Icons.lock_outline, color: colors.lightBlue),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: colors.pink400, width: 2),
                        ),
                      ),
                    ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const docforgotpassword()));
                        },
                        child: const Text(
                          "Forgot Password?",
                          style: TextStyle(color: colors.lightBlue, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _isLoading ? null : _loginDoctor,
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.lightBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 2,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              "Login",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                    const SizedBox(height: 24),
                    
                    // --- SOCIAL LOGIN DIVIDER ---
                    Row(
                      children: [
                        const Expanded(child: Divider(thickness: 1)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            "OR",
                            style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Expanded(child: Divider(thickness: 1)),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // --- SOCIAL LOGIN BUTTONS ---
                    Column(
                      children: [
                        // Google Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton(
                            onPressed: () {
                               ScaffoldMessenger.of(context).showSnackBar(
                                 const SnackBar(content: Text('Google Sign-In requires native Firebase setup.'))
                               );
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset('assets/images/google_icon.png', height: 24, width: 24, errorBuilder: (context, error, stackTrace) => const Icon(Icons.g_mobiledata, color: Colors.red, size: 30)),
                                const SizedBox(width: 12),
                                const Text(
                                  "Login with Google",
                                  style: TextStyle(color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Facebook Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton(
                            onPressed: () {
                               ScaffoldMessenger.of(context).showSnackBar(
                                 const SnackBar(content: Text('Facebook Sign-In requires native Facebook App setup.'))
                               );
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFF1877F2), // Facebook Official Blue
                              side: const BorderSide(color: Color(0xFF1877F2)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.facebook, color: Colors.white, size: 26),
                                SizedBox(width: 12),
                                Text(
                                  "Login with Facebook",
                                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?",
                          style: TextStyle(color: Colors.grey[700], fontSize: 14),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const docregistrationscreen()));
                          },
                          child: const Text(
                            "Sign Up",
                            style: TextStyle(
                              color: colors.lightBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
