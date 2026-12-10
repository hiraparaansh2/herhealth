import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/utils/shared_prefs_helper.dart'; // Import SharedPrefsHelper

class docprofiledetails extends StatefulWidget {
  const docprofiledetails({super.key});

  @override
  State<docprofiledetails> createState() => docprofiledetailsstate();
}

class docprofiledetailsstate extends State<docprofiledetails> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Personal controllers
  final TextEditingController fullname = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController phonenumber = TextEditingController();
  
  // Other Controllers (assuming they exist below in your file)
  final TextEditingController phone = TextEditingController();
  final TextEditingController gender = TextEditingController();

  // Professional controllers
  final TextEditingController registrationnumber = TextEditingController();
  final TextEditingController specialization = TextEditingController();
  final TextEditingController qualification = TextEditingController();
  final TextEditingController experienceyears = TextEditingController();
  final TextEditingController hospitalorclinic = TextEditingController();
  final TextEditingController consultationfee = TextEditingController();

  File? profileImage;
  final ImagePicker imagePicker = ImagePicker();
  bool _isLoadingData = true; // Added loading state for fetching data

  final List<String> specializationList = [
    'General Physician',
    'Gynecologist',
    'Obstetrician',
    'Pediatrician',
    'Dermatologist',
    'Cardiologist',
    'Oncologist',
    'Endocrinologist',
    'Psychiatrist',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadLocalDoctorData(); // Changed to load from local session first
  }

  Future<void> _loadLocalDoctorData() async {
    try {
      // Fetching data saved during docregisterscreen directly from SharedPreferences
      String? savedName = await SharedPrefsHelper.getFullName();
      String? savedEmail = await SharedPrefsHelper.getEmail();
      
      // Since phone is not explicitly in getter, we can either add a getter in SharedPrefsHelper
      // or fetch it if we had one. Let's try to fetch from Firebase as a fallback, 
      // but primarily populate what we have locally.
      
      if (mounted) {
        setState(() {
          if (savedName != null) fullname.text = savedName;
          if (savedEmail != null) email.text = savedEmail;
        });
      }

      // Also fetch complete data from Firebase to ensure phone number and everything is perfectly synced
      await _fetchDoctorData();
    } catch (e) {
      debugPrint("Error loading local data: $e");
      await _fetchDoctorData();
    }
  }

  Future<void> _fetchDoctorData() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DatabaseReference dbRef = FirebaseDatabase.instance.ref().child('doctorregister').child(user.uid);
        DataSnapshot snapshot = await dbRef.get();

        if (snapshot.exists) {
          Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
          
          if (mounted) {
            setState(() {
              fullname.text = data['fullName'] ?? fullname.text;
              email.text = data['email'] ?? email.text;
              phonenumber.text = data['phone'] ?? '';
              phone.text = data['phone'] ?? ''; // if you are using 'phone' instead of 'phonenumber'
              _isLoadingData = false;
            });
          }
        } else {
          if (mounted) {
            setState(() => _isLoadingData = false);
          }
        }
      } else {
        if (mounted) {
          setState(() => _isLoadingData = false);
        }
      }
    } catch (e) {
      debugPrint("Error fetching doctor data: $e");
      if (mounted) {
        setState(() => _isLoadingData = false);
      }
    }
  }

  @override
  void dispose() {
    fullname.dispose();
    email.dispose();
    phone.dispose();
    gender.dispose();
    registrationnumber.dispose();
    specialization.dispose();
    qualification.dispose();
    experienceyears.dispose();
    hospitalorclinic.dispose();
    consultationfee.dispose();
    super.dispose();
  }

  Future<void> pickImage(ImageSource source) async {
    final XFile? pickedFile = await imagePicker.pickImage(
      source: source,
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        profileImage = File(pickedFile.path);
      });
    }
  }

  void showFullScreenImage() {
    if (profileImage == null) {
      showImagePickerOptions();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                tooltip: 'Change Photo',
                onPressed: () {
                  Navigator.of(context).pop();
                  showImagePickerOptions();
                },
              ),
            ],
          ),
          body: Center(
            child: InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.file(
                profileImage!,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Wrap(
              children: [
                ListTile(
                  leading: Icon(Icons.photo_library_outlined, color: colors.lightBlue400),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.camera_alt_outlined, color: colors.lightBlue400),
                  title: const Text('Take a Photo'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    pickImage(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> saveProfile() async {
    FocusScope.of(context).unfocus();

    if (formKey.currentState!.validate()) {
      final doctorPayload = {
        'fullname': fullname.text.trim(),
        'email': email.text.trim(),
        'phone': phone.text.trim(),
        'gender': gender.text.trim(),
        'registrationnumber': registrationnumber.text.trim().toUpperCase(),
        'specialization': specialization.text.trim(),
        'qualification': qualification.text.trim(),
        'experienceyears': experienceyears.text.trim(),
        'hospitalorclinic': hospitalorclinic.text.trim(),
        'consultationfee': consultationfee.text.trim(),
        'imagePath': profileImage?.path,
        'createdAt': ServerValue.timestamp,
      };

      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      // Keyed by uid so database rules can limit each profile to its owner.
      await FirebaseDatabase.instance.ref().child('doctorprofile').child(uid).set(doctorPayload);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Doctor profile saved for Dr. ${doctorPayload['fullname']}'),
          backgroundColor: colors.pink400,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget buildHeading(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: colors.lightBlue400,
      ),
    );
  }

  Widget buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        label,
        style: TextStyle(
          color: colors.lightBlue400,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration buildDecoration(String hint, IconData icon, {Widget? suffixIcon, bool enabled = true}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      prefixIcon: Icon(icon, color: colors.lightBlue400, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: enabled ? Colors.white : Colors.grey.shade100, // Dim background if disabled
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      disabledBorder: OutlineInputBorder( // Disabled border added
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.pink400, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: colors.lightBlue),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.white,
        automaticallyImplyLeading: false,
      ),
      backgroundColor: colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Stack(
                    children: [
                      GestureDetector(
                        onTap: showFullScreenImage,
                        child: CircleAvatar(
                          radius: 65,
                          backgroundColor: colors.lightBlue400.withValues(alpha: 0.15),
                          backgroundImage:
                          profileImage != null ? FileImage(profileImage!) : null,
                          child: profileImage == null
                              ? Icon(Icons.medical_services_outlined,
                              size: 55, color: colors.lightBlue400)
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: showImagePickerOptions,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: colors.lightBlue400,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt,
                                size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Center(child: buildHeading("personal details")),
                const SizedBox(height: 12),
                buildInputLabel("doctor full name"),
                TextFormField(
                  controller: fullname,
                  enabled: false, // Made read-only
                  style: TextStyle(color: Colors.grey.shade700), // Dim text
                  decoration: buildDecoration(
                      "enter full name (e.g., Dr. Sarah Khan)", Icons.person_outline, enabled: false),
                ),
                const SizedBox(height: 16),
                buildInputLabel("official email"),
                TextFormField(
                  controller: email,
                  enabled: false, // Made read-only
                  style: TextStyle(color: Colors.grey.shade700), // Dim text
                  decoration: buildDecoration("doctor's email address", Icons.email_outlined, enabled: false),
                ),
                const SizedBox(height: 16),
                buildInputLabel("contact phone"),
                TextFormField(
                  controller: phone,
                  enabled: false, // Made read-only
                  style: TextStyle(color: Colors.grey.shade700), // Dim text
                  decoration: buildDecoration(
                      "10-digit mobile number", Icons.phone_outlined, enabled: false),
                ),
                const SizedBox(height: 16),
                buildInputLabel("gender"),
                DropdownButtonFormField<String>(
                  decoration: buildDecoration("select gender", Icons.wc_outlined),
                  items: ['Female', 'Male', 'Other']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) gender.text = val;
                  },
                  validator: (value) {
                    if (gender.text.isEmpty) {
                      return 'please select gender';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Center(child: buildHeading("professional details")),
                const SizedBox(height: 12),
                buildInputLabel("medical registration number"),
                TextFormField(
                  controller: registrationnumber,
                  textCapitalization: TextCapitalization.characters,
                  decoration: buildDecoration(
                      "MCI / NMC license number", Icons.badge_outlined),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'medical registration number is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                buildInputLabel("specialization"),
                DropdownButtonFormField<String>(
                  decoration: buildDecoration(
                      "select area of specialty", Icons.local_hospital_outlined),
                  items: specializationList
                      .map((spec) =>
                      DropdownMenuItem(value: spec, child: Text(spec)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) specialization.text = val;
                  },
                  validator: (value) {
                    if (specialization.text.isEmpty) {
                      return 'please select specialization';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                buildInputLabel("qualification degrees"),
                TextFormField(
                  controller: qualification,
                  textCapitalization: TextCapitalization.characters,
                  decoration: buildDecoration(
                      "e.g., MBBS, MD, MS, DGO", Icons.school_outlined),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'qualifications are required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                buildInputLabel("years of experience"),
                TextFormField(
                  controller: experienceyears,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  decoration: buildDecoration(
                      "e.g., 8", Icons.timeline_outlined),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'experience is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                buildInputLabel("hospital / clinic name"),
                TextFormField(
                  controller: hospitalorclinic,
                  textCapitalization: TextCapitalization.words,
                  decoration: buildDecoration(
                      "associated clinic or hospital", Icons.domain_outlined),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'hospital or clinic name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                buildInputLabel("consultation fee (₹)"),
                TextFormField(
                  controller: consultationfee,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(5),
                  ],
                  decoration: buildDecoration(
                      "fee per visit/session", Icons.currency_rupee_outlined),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'consultation fee is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.lightBlue400,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "save doctor profile",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}