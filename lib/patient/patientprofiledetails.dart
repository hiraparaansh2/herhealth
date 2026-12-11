import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/widgets/common.dart';
import 'package:intl/intl.dart';

/// MY PROFILE (patient).
///
/// GET /api/users/me loads the profile, PUT /api/users/me saves it.
/// Email and phone come from the login (Firebase) and cannot be edited here.
class profiledetails extends StatefulWidget {
  const profiledetails({super.key});

  @override
  State<profiledetails> createState() => profiledetailsstate();
}

class profiledetailsstate extends State<profiledetails> {
  static const List<String> bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fullname = TextEditingController();
  final TextEditingController displayName = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController dob = TextEditingController();
  final TextEditingController emergencynumber = TextEditingController();

  DateTime? selectedDate;
  String? bloodGroup;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    fullname.dispose();
    displayName.dispose();
    email.dispose();
    phone.dispose();
    dob.dispose();
    emergencynumber.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final Map<String, dynamic> me = Map<String, dynamic>.from(await ApiService.get('users/me'));
      if (!mounted) return;
      fullname.text = me['name'] ?? '';
      displayName.text = me['displayName'] ?? '';
      email.text = me['email'] ?? '';
      phone.text = me['phone'] ?? '';
      emergencynumber.text = me['emergencyContact'] ?? '';
      bloodGroup = bloodGroups.contains(me['bloodGroup']) ? me['bloodGroup'] : null;
      selectedDate = me['dateOfBirth'] == null ? null : DateTime.tryParse(me['dateOfBirth']);
      dob.text = selectedDate == null ? '' : DateFormat('dd/MM/yyyy').format(selectedDate!);
      setState(() => _loading = false);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.message;
        });
      }
    }
  }

  Future<void> pickDateOfBirth() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now.subtract(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
        dob.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await ApiService.put('users/me', {
        'name': fullname.text.trim(),
        'displayName': displayName.text.trim(),
        if (selectedDate != null) 'dateOfBirth': DateFormat('yyyy-MM-dd').format(selectedDate!),
        'bloodGroup': bloodGroup ?? '',
        'emergencyContact': emergencynumber.text.trim(),
      });
      await Session.refresh();
      if (mounted) showMessage(context, 'Profile saved');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  Widget buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 14),
      child: Text(label, style: const TextStyle(color: colors.pink400, fontSize: 14, fontWeight: FontWeight.w600)),
    );
  }

  InputDecoration buildDecoration(String hint, IconData icon, {bool enabled = true}) {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      prefixIcon: Icon(icon, color: colors.pink400, size: 20),
      filled: true,
      fillColor: enabled ? Colors.white : Colors.grey.shade100,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(Colors.grey.shade300),
      enabledBorder: border(Colors.grey.shade300),
      disabledBorder: border(Colors.grey.shade300),
      focusedBorder: border(colors.pink400, 1.8),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingView();
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);

    final String initial = fullname.text.isEmpty ? '?' : fullname.text[0].toUpperCase();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: colors.pink100,
                child: Text(initial,
                    style: const TextStyle(fontSize: 40, color: colors.pink700, fontWeight: FontWeight.bold)),
              ),
            ),
            buildInputLabel('Full name'),
            TextFormField(
              controller: fullname,
              decoration: buildDecoration('Enter your full name', Icons.person_outline),
              validator: (v) {
                final length = (v ?? '').trim().length;
                return length < 2 || length > 80 ? 'Name must be 2 to 80 characters' : null;
              },
            ),
            buildInputLabel('Private name shown to doctors (optional)'),
            TextFormField(
              controller: displayName,
              maxLength: 100,
              decoration: buildDecoration('Leave empty to show your real name', Icons.badge_outlined),
            ),
            buildInputLabel('Email'),
            TextFormField(
              controller: email,
              enabled: false,
              decoration: buildDecoration('Email', Icons.email_outlined, enabled: false),
            ),
            if (phone.text.isNotEmpty) ...[
              buildInputLabel('Phone'),
              TextFormField(
                controller: phone,
                enabled: false,
                decoration: buildDecoration('Phone', Icons.phone_outlined, enabled: false),
              ),
            ],
            buildInputLabel('Date of birth'),
            TextFormField(
              controller: dob,
              readOnly: true,
              onTap: pickDateOfBirth,
              decoration: buildDecoration('DD/MM/YYYY', Icons.calendar_today_outlined),
            ),
            buildInputLabel('Emergency contact number'),
            TextFormField(
              controller: emergencynumber,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
              decoration: buildDecoration('Guardian or relative contact', Icons.emergency_outlined),
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return null; // optional
                if (value.length != 10) return 'Enter a valid 10-digit phone number';
                return null;
              },
            ),
            buildInputLabel('Blood group'),
            DropdownButtonFormField<String>(
              initialValue: bloodGroup,
              decoration: buildDecoration('Select blood group', Icons.bloodtype_outlined),
              items: [for (final g in bloodGroups) DropdownMenuItem(value: g, child: Text(g))],
              onChanged: (value) => setState(() => bloodGroup = value),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _saving ? null : saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.pink400,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(_saving ? 'Saving...' : 'Save details',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
