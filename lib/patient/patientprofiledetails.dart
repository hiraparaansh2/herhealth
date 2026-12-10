import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/utils/shared_prefs_helper.dart'; // Import SharedPrefsHelper

class profiledetails extends StatefulWidget {
  const profiledetails({super.key});

  @override
  State<profiledetails> createState() => profiledetailsstate();
}

class profiledetailsstate extends State<profiledetails> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController fullname = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController dob = TextEditingController();
  final TextEditingController emergencynumber = TextEditingController();
  final TextEditingController bloodgroup = TextEditingController();

  DateTime? selectedDate;
  File? profileImage;
  final ImagePicker imagePicker = ImagePicker();
  bool _isLoadingData = true; // Added loading state

  @override
  void initState() {
    super.initState();
    _loadLocalPatientData();
  }

  Future<void> _loadLocalPatientData() async {
    try {
      String? savedName = await SharedPrefsHelper.getFullName();
      String? savedEmail = await SharedPrefsHelper.getEmail();
      
      if (mounted) {
        setState(() {
          if (savedName != null) fullname.text = savedName;
          if (savedEmail != null) email.text = savedEmail;
        });
      }
      
      await _fetchPatientData();
    } catch (e) {
      debugPrint("Error loading local patient data: $e");
      await _fetchPatientData();
    }
  }

  Future<void> _fetchPatientData() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DatabaseReference dbRef = FirebaseDatabase.instance.ref().child('patientregister').child(user.uid);
        DataSnapshot snapshot = await dbRef.get();

        if (snapshot.exists) {
          Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
          
          if (mounted) {
            setState(() {
              fullname.text = data['fullName'] ?? fullname.text;
              email.text = data['email'] ?? email.text;
              phone.text = data['phone'] ?? '';
              _isLoadingData = false;
            });
          }
        } else {
          if (mounted) setState(() => _isLoadingData = false);
        }
      } else {
        if (mounted) setState(() => _isLoadingData = false);
      }
    } catch (e) {
      debugPrint("Error fetching patient data: $e");
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  @override
  void dispose() {
    fullname.dispose();
    email.dispose();
    phone.dispose();
    dob.dispose();
    emergencynumber.dispose();
    bloodgroup.dispose();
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
                  leading: Icon(Icons.photo_library_outlined, color: colors.pink400),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.camera_alt_outlined, color: colors.pink400),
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

  Future<void> pickDateOfBirth() async {
    final DateTime now = DateTime.now();
      final DateTime eighteenYearsBack = DateTime(now.year,now.month, now.day);

    final DateTime? picked = await showDatePicker(
    context: context,
    initialDate: selectedDate ?? eighteenYearsBack,
    firstDate: DateTime(1900),
    lastDate: now,
    builder: (context, child) {
    return Theme(
    data: Theme.of(context).copyWith(
    colorScheme: ColorScheme.light(
    primary: colors.pink400,
    onPrimary: Colors.white,
    onSurface: Colors.black87,
    ),
    ),
    child: child!,
    );
    },
    );

    if (picked != null) {
    setState(() {
    selectedDate = picked;
    dob.text =
    "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
    });
    }
  }

  Future<void> saveProfile() async {
    FocusScope.of(context).unfocus();

    if (formKey.currentState!.validate()) {
      final profilePayload = {
        'fullname': fullname.text.trim(),
        'email': email.text.trim(),
        'phone': phone.text.trim(),
        'dob': dob.text.trim(),
        'emergencynumber': emergencynumber.text.trim(),
        'bloodgroup': bloodgroup.text.trim().toUpperCase(),
        'imagePath': profileImage?.path,
        'createdAt': ServerValue.timestamp,
      };

      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      // Keyed by uid so database rules can limit each profile to its owner.
      await FirebaseDatabase.instance.ref().child('patientprofile').child(uid).set(profilePayload);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profile saved for ${profilePayload['fullname']}'),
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
        color: colors.pink400,
      ),
    );
  }

  Widget buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        label,
        style: TextStyle(
          color: colors.pink400,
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
      prefixIcon: Icon(icon, color: colors.pink400, size: 20),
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
      disabledBorder: OutlineInputBorder(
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
          child: CircularProgressIndicator(color: colors.pink400),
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
                          backgroundColor: colors.pink400.withValues(alpha: 0.15),
                          backgroundImage:
                          profileImage != null ? FileImage(profileImage!) : null,
                          child: profileImage == null
                              ? Icon(Icons.person_rounded, size: 60, color: colors.pink400)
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
                              color: colors.pink400,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Center(child: buildHeading("basic details",)),
                const SizedBox(height: 12),
                buildInputLabel("full name"),
                TextFormField(
                  controller: fullname,
                  enabled: false,
                  style: TextStyle(color: Colors.grey.shade700),
                  decoration: buildDecoration("enter your full name", Icons.person_outline, enabled: false),
                ),
                const SizedBox(height: 16),
                buildInputLabel("email"),
                TextFormField(
                  controller: email,
                  enabled: false,
                  style: TextStyle(color: Colors.grey.shade700),
                  decoration: buildDecoration("email id", Icons.email_outlined, enabled: false),
                ),
                const SizedBox(height: 16),
                buildInputLabel("phone"),
                TextFormField(
                  controller: phone,
                  enabled: false,
                  style: TextStyle(color: Colors.grey.shade700),
                  decoration: buildDecoration("10-digit mobile number", Icons.phone_outlined, enabled: false),
                ),
                const SizedBox(height: 24),
                Center(child: buildHeading("other details")),
                const SizedBox(height: 12),
                buildInputLabel("date of birth"),
                TextFormField(
                  controller: dob,
                  readOnly: true,
                  onTap: pickDateOfBirth,
                  decoration: buildDecoration(
                    "DD/MM/YYYY",
                    Icons.calendar_today_outlined,
                    suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'please select date of birth';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                buildInputLabel("emergency number"),
                TextFormField(
                  controller: emergencynumber,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: buildDecoration("guardian or relative contact", Icons.emergency_outlined),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'emergency contact number is required';
                    }
                    if (value.trim().length != 10) {
                      return 'enter a valid 10-digit phone number';
                    }
                    if (value.trim() == phone.text.trim()) {
                      return 'cannot be identical to primary phone';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                buildInputLabel("blood group"),
                TextFormField(
                  controller: bloodgroup,
                  textCapitalization: TextCapitalization.characters,
                  decoration: buildDecoration("enter blood group", Icons.bloodtype_outlined),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'blood group is required';
                    }
                    final bloodPattern = RegExp(r'^(A|B|AB|O)[+-]$', caseSensitive: false);
                    if (!bloodPattern.hasMatch(value.trim())) {
                      return 'valid types: A+, A-, B+, B-, AB+, AB-, O+, O-';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.pink400,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "save details",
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