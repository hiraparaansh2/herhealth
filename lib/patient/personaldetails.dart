import 'dart:io';

import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/loginscreen.dart';
import 'package:image_picker/image_picker.dart';

class personaldetails extends StatefulWidget {
  const personaldetails({super.key});

  @override
  State<personaldetails> createState() => personaldetailsState();
}

class personaldetailsState extends State<personaldetails> {

  static const Color pink400 = Color(0xFFFF809F);
  static const Color lightPink = Color(0xFFFCE4EC);

  TextEditingController _firstNameController =
  TextEditingController();

  final TextEditingController _lastNameController =
  TextEditingController();

  final TextEditingController _surnameController =
  TextEditingController();

  final TextEditingController _dobController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  final TextEditingController _confirmPasswordController =
  TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  File? _profileImage;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _surnameController.dispose();
    _dobController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }


  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _profileImage = File(image.path);
      });
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "select profile photo",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera);
                      },
                      child: Column(
                        children: const [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: lightPink,
                            child: Icon(
                              Icons.camera_alt,
                              color: pink400,
                              size: 28,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text("Camera"),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery);
                      },
                      child: Column(
                        children: const [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: lightPink,
                            child: Icon(
                              Icons.photo_library,
                              color: pink400,
                              size: 28,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text("Gallery"),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }


  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: pink400,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _dobController.text =
        "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
      });
    }
  }


  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,

      prefixIcon: Icon(
        icon,
        color: pink400,
      ),

      suffixIcon: suffixIcon,

      filled: true,
      fillColor: Colors.grey.shade50,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: pink400,
          width: 2,
        ),
      ),
    );
  }


  void _saveDetails() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_dobController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select your date of birth"),
        ),
      );
      return;
    }

    if (_passwordController.text !=
        _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Passwords do not match"),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "personal details are updated successfully",
        ),
        backgroundColor: Colors.black,
      ),
    );

     Navigator.pushReplacement(
       context,
       MaterialPageRoute(
         builder: (context) => const loginscreen(),
       ),
     );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightPink,


      appBar: AppBar(
        backgroundColor: pink400,
        elevation: 0,

        centerTitle: true,

        title: const Text(
          "Personal Details",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            child: Column(
              children: [

                // -------------------------------------------------
                // PROFILE IMAGE
                // -------------------------------------------------

                Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,

                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,

                        border: Border.all(
                          color: pink400,
                          width: 3,
                        ),
                      ),

                      child: ClipOval(
                        child: _profileImage != null
                            ? Image.file(
                          _profileImage!,
                          fit: BoxFit.cover,
                        )
                            : const Icon(
                          Icons.person,
                          size: 70,
                          color: pink400,
                        ),
                      ),
                    ),

                    // Camera Button
                    Positioned(
                      bottom: 0,
                      right: 0,

                      child: GestureDetector(
                        onTap: _showImageOptions,

                        child: Container(
                          width: 40,
                          height: 40,

                          decoration: const BoxDecoration(
                            color: pink400,
                            shape: BoxShape.circle,
                          ),

                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 21,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                const Text(
                  "Add Profile Photo",
                  style: TextStyle(
                    color: pink400,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "my profile",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: pink400,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  "Enter your personal information",
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 25),

                // -------------------------------------------------
                // FIRST NAME
                // -------------------------------------------------

                TextFormField(
                  controller: _firstNameController,

                  keyboardType: TextInputType.name,

                  decoration: _inputDecoration(
                    hint: "First Name",
                    icon: Icons.person_outline,
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter first name";
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                TextFormField(
                  controller: _lastNameController,

                  keyboardType: TextInputType.name,

                  decoration: _inputDecoration(
                    hint: "Last Name",
                    icon: Icons.person_outline,
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter last name";
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // -------------------------------------------------
                // SURNAME
                // -------------------------------------------------

                TextFormField(
                  controller: _surnameController,

                  keyboardType: TextInputType.name,

                  decoration: _inputDecoration(
                    hint: "Surname",
                    icon: Icons.badge_outlined,
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter surname";
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),


                TextFormField(
                  controller: _dobController,

                  readOnly: true,

                  onTap: () {
                    _selectDate(context);
                  },

                  decoration: _inputDecoration(
                    hint: "Date of Birth",
                    icon: Icons.calendar_today_outlined,
                  ),

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please select date of birth";
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                TextFormField(
                  controller: _passwordController,

                  obscureText: _obscurePassword,

                  decoration: _inputDecoration(
                    hint: "Password",
                    icon: Icons.lock_outline,

                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword =
                          !_obscurePassword;
                        });
                      },

                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,

                        color: pink400,
                      ),
                    ),
                  ),

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter password";
                    }

                    if (value.length < 6) {
                      return "Password must contain 6 characters";
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),


                TextFormField(
                  controller: _confirmPasswordController,

                  obscureText: _obscureConfirmPassword,

                  decoration: _inputDecoration(
                    hint: "Confirm Password",
                    icon: Icons.lock_reset_outlined,

                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword =
                          !_obscureConfirmPassword;
                        });
                      },

                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: pink400,
                      ),
                    ),
                  ),

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please confirm password";
                    }

                    if (value != _passwordController.text) {
                      return "Passwords do not match";
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(
                    onPressed: _saveDetails,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: pink400,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),

                      elevation: 2,
                    ),

                    child: const Text(
                      "Save & Continue",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.local_hospital,
                      color: pink400,
                      size: 18,
                    ),

                    const SizedBox(width: 5),

                    Text(
                      "HerHealth Hospital",
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}