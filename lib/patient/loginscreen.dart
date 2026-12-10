
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/forgotpassword.dart';
import 'package:herhealth/patient/homepage.dart';
import 'package:herhealth/patient/registrationscreen.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/utils/shared_prefs_helper.dart'; // Import SharedPrefsHelper

class loginscreen extends StatefulWidget {
  final String? initialEmail;
  final String? initialPassword;

  const loginscreen({
    super.key,
    this.initialEmail,
    this.initialPassword,
  });

  @override
  State<loginscreen> createState() => loginscreenState();
}

class loginscreenState extends State<loginscreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FirebaseAuth auth = FirebaseAuth.instance;

  bool isPasswordVisible = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null) {
      emailController.text = widget.initialEmail!;
    }
    if (widget.initialPassword != null) {
      passwordController.text = widget.initialPassword!;
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: colors.pink700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();

    if (!formKey.currentState!.validate()) {
      return;
    }

    final String email = emailController.text.trim();
    final String password = passwordController.text;

    setState(() {
      isLoading = true;
    });

    try {
      // Admins log in here with their own Firebase account; the backend decides who is an admin.
      UserCredential userCredential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      String fullName = "Patient Name";
      String phone = "";
      if (userCredential.user != null) {
        try {
          final snapshot = await FirebaseDatabase.instance.ref().child('patientregister').child(userCredential.user!.uid).get();
          if (snapshot.exists) {
            final data = snapshot.value as Map<dynamic, dynamic>;
            fullName = data['fullName'] ?? "Patient Name";
            phone = data['phone'] ?? "";
          }
        } catch (e) {
          debugPrint("Failed to fetch user details during login: $e");
        }

        // Register / refresh this user in the backend and get their real role.
        final backendUser = await Session.syncAfterLogin(role: 'PATIENT', name: fullName, phone: phone);

        if (backendUser?.role == 'DOCTOR') {
          await auth.signOut();
          showMessage('This account is registered as a doctor. Please use the doctor login.');
          return;
        }

        if (backendUser?.role == 'ADMIN') {
          await auth.signOut();
          showMessage('Admin accounts sign in to the HerHealth admin panel, not the app.');
          return;
        }

        await SharedPrefsHelper.saveUserSession(
          uid: userCredential.user!.uid,
          email: email,
          fullName: backendUser?.name ?? fullName,
          phone: phone,
          role: 'patient',
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const homepage(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String message;

        switch (e.code) {
          case 'invalid-email':
            message = 'Please enter a valid email address.';
            break;
          case 'invalid-credential':
          case 'user-not-found':
          case 'wrong-password':
            message = 'Invalid email or password.';
            break;
          case 'user-disabled':
            message = 'This account has been disabled.';
            break;
          case 'too-many-requests':
            message = 'Too many attempts. Please try again later.';
            break;
          case 'network-request-failed':
            message = 'Please check your internet connection.';
            break;
          default:
            message = 'Login failed. Please try again.';
        }

        showMessage(message);
      }
    } on LoginFailed catch (e) {
      showMessage(e.message);
    } catch (e) {
      if (mounted) showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> forgotPassword() async {
    final String email = emailController.text.trim();

    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showMessage('Enter a valid email address first.');
      return;
    }

    try {
      await auth.sendPasswordResetEmail(email: email);
      showMessage('Password reset link sent to your email.');
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Unable to send reset email.');
    } catch (e) {
      showMessage('Something went wrong. Please try again.');
    }
  }

  InputDecoration inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: Colors.grey.shade400,
        fontSize: 14,
      ),
      prefixIcon: Icon(
        icon,
        color: colors.pink400,
      ),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: colors.pink400,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: colors.pink400,
          ),
          onPressed: isLoading
              ? null
              : () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 8,
          ),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Text(
                  'Welcome Back!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colors.pink400,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Login to your account',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 36),

                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  enabled: !isLoading,
                  decoration: inputDecoration(
                    hint: 'Email Address',
                    icon: Icons.person_outline,
                  ),
                  validator: (value) {
                    final String email = value?.trim() ?? '';

                    if (email.isEmpty) {
                      return 'Email is required.';
                    }

                    if (!RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(email)) {
                      return 'Enter a valid email address.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 18),

                TextFormField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  textInputAction: TextInputAction.done,
                  enabled: !isLoading,
                  onFieldSubmitted: (value) {
                    if (!isLoading) {
                      login();
                    }
                  },
                  decoration: inputDecoration(
                    hint: 'Password',
                    icon: Icons.lock_outline,
                  ).copyWith(
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                      icon: Icon(
                        isPasswordVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: colors.pink400,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password is required.';
                    }

                    if (value.length < 6) {
                      return 'Password must be at least 6 characters.';
                    }

                    return null;
                  },
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: (){
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>forgotpassword()));
                    },
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: colors.pink400,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: isLoading ? null : login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.pink400,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: colors.pink200,
                    disabledForegroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text(
                    'Login',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account?",
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 14,
                      ),
                    ),
                    TextButton(
                      onPressed: isLoading
                          ? null
                          : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const registrationscreen(),
                          ),
                        );
                      },
                      child: Text(
                        'Register',
                        style: TextStyle(
                          color: colors.pink400,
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
    );
  }
}