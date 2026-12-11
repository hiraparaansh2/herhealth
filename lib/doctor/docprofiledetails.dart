import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/finddoctors.dart' show DoctorAvatar;
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/widgets/common.dart';
import 'package:image_picker/image_picker.dart';

/// MY DOCTOR PROFILE: professional details, photo and verification documents.
///
/// A doctor account has two parts in the backend:
///   - the user (name, email)            -> created at registration
///   - the doctor profile (this screen)  -> POST /api/doctors/profile the first time,
///                                          PUT  /api/doctors/profile afterwards
/// The admin verifies the profile (using the uploaded documents) before patients can see it.
///
/// Files are uploaded to our own backend (POST /api/files) and only their path is saved.
class docprofiledetails extends StatefulWidget {
  /// true when opened as its own page; false inside the profile drawer
  final bool showAppBar;

  const docprofiledetails({super.key, this.showAppBar = false});

  @override
  State<docprofiledetails> createState() => docprofiledetailsstate();
}

class docprofiledetailsstate extends State<docprofiledetails> {
  static const Map<String, String> documentTypes = {
    'DEGREE': 'Degree certificate',
    'REGISTRATION_CERTIFICATE': 'Medical registration certificate',
    'ID_PROOF': 'Identity proof',
  };

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController specialization = TextEditingController();
  final TextEditingController registrationnumber = TextEditingController();
  final TextEditingController qualification = TextEditingController();
  final TextEditingController experienceyears = TextEditingController();
  final TextEditingController consultationfee = TextEditingController();
  final TextEditingController bio = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _uploading = false;
  String? _error;

  Map<String, dynamic>? _doctor; // null = the profile is not created yet
  List _categories = []; // every category the admin created
  final Set<String> _selectedCategories = {};
  String? _imageUrl;
  List _documents = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    specialization.dispose();
    registrationnumber.dispose();
    qualification.dispose();
    experienceyears.dispose();
    consultationfee.dispose();
    bio.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _categories = await ApiService.get('categories');
      try {
        _doctor = Map<String, dynamic>.from(await ApiService.get('doctors/profile'));
      } on ApiException catch (e) {
        if (e.status != 404) rethrow; // 404 = no profile yet, show the empty form
        _doctor = null;
      }
      final d = _doctor;
      if (d != null) {
        specialization.text = d['specialization'] ?? '';
        registrationnumber.text = d['registrationNumber'] ?? '';
        qualification.text = d['qualification'] ?? '';
        experienceyears.text = '${d['experienceYears'] ?? ''}';
        consultationfee.text = '${d['consultationFee'] ?? ''}';
        bio.text = d['bio'] ?? '';
        _imageUrl = d['profileImageUrl'];
        _selectedCategories
          ..clear()
          ..addAll([for (final c in d['categories'] ?? []) c['publicId'] as String]);
        _documents = await ApiService.get('doctors/${d['publicId']}/documents');
      }
      if (mounted) setState(() => _loading = false);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.message;
        });
      }
    }
  }

  /// Lets the doctor choose a picture and uploads it. Returns the stored path or null.
  Future<String?> _pickAndUpload() async {
    final XFile? file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    if (file == null) return null;
    setState(() => _uploading = true);
    try {
      return await ApiService.upload(await file.readAsBytes(), file.name);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
      return null;
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _changePhoto() async {
    final url = await _pickAndUpload();
    if (url == null || !mounted) return;
    setState(() => _imageUrl = url);
    showMessage(context, 'Photo uploaded. Tap "Save profile" to keep it.');
  }

  Future<void> saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;
    if (_selectedCategories.isEmpty) {
      showMessage(context, 'Select at least one category.', error: true);
      return;
    }

    setState(() => _saving = true);
    final body = {
      'categoryPublicIds': _selectedCategories.toList(),
      'specialization': specialization.text.trim(),
      'registrationNumber': registrationnumber.text.trim(),
      'experienceYears': int.parse(experienceyears.text.trim()),
      'qualification': qualification.text.trim(),
      'consultationFee': num.parse(consultationfee.text.trim()),
      'bio': bio.text.trim(),
      if (_imageUrl != null && _imageUrl!.isNotEmpty) 'profileImageUrl': _imageUrl,
    };
    try {
      final bool isNew = _doctor == null;
      if (isNew) {
        await ApiService.post('doctors/profile', body);
      } else {
        await ApiService.put('doctors/profile', body);
      }
      if (!mounted) return;
      showMessage(context, isNew ? 'Profile created. Now upload your documents for verification.' : 'Profile saved');
      await _load();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _addDocument(String type) async {
    final url = await _pickAndUpload();
    if (url == null) return;
    try {
      await ApiService.post('doctors/documents', {'documentType': type, 'fileUrl': url});
      if (mounted) showMessage(context, 'Document uploaded');
      await _load();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
  }

  InputDecoration buildDecoration(String label, IconData icon, [String? hint]) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: colors.lightBlue700, size: 20),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  String? _required(String? v) => (v ?? '').trim().length < 2 ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final Widget body = _loading
        ? const LoadingView()
        : _error != null
            ? ErrorView(message: _error!, onRetry: _load)
            : _form();
    if (!widget.showAppBar) return body;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Doctor Profile')),
      body: body,
    );
  }

  Widget _form() {
    final String status = _doctor?['verificationStatus'] ?? '';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Stack(children: [
                DoctorAvatar(imageUrl: _imageUrl, radius: 52),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _uploading ? null : _changePhoto,
                    child: const CircleAvatar(
                      radius: 17,
                      backgroundColor: colors.lightBlue700,
                      child: Icon(Icons.camera_alt, size: 17, color: Colors.white),
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            if (_uploading) const LinearProgressIndicator(),
            if (_doctor == null)
              const Text(
                'Fill in your professional details. The admin will verify them before patients can book you.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.secondaryText),
              )
            else
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('Verification: '),
                StatusChip(status),
              ]),
            const SizedBox(height: 18),
            TextFormField(
              controller: specialization,
              decoration: buildDecoration('Specialization', Icons.medical_services_outlined, 'Gynecologist'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: qualification,
              decoration: buildDecoration('Qualification', Icons.school_outlined, 'MBBS, MD'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: registrationnumber,
              decoration: buildDecoration('Medical registration number', Icons.badge_outlined),
              validator: (v) => (v ?? '').trim().length < 3 ? 'At least 3 characters' : null,
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: experienceyears,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
                  decoration: buildDecoration('Experience (years)', Icons.work_outline),
                  validator: (v) {
                    final years = int.tryParse((v ?? '').trim());
                    return years == null || years > 70 ? '0 to 70' : null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: consultationfee,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  decoration: buildDecoration('Fee (₹)', Icons.currency_rupee),
                  validator: (v) => num.tryParse((v ?? '').trim()) == null ? 'Enter the fee' : null,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            TextFormField(
              controller: bio,
              maxLines: 3,
              maxLength: 2000,
              decoration: buildDecoration('About you (optional)', Icons.info_outline),
            ),
            const Text('Categories (up to 5)', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            if (_categories.isEmpty)
              const Text('The admin has not created any category yet.', style: TextStyle(color: colors.error)),
            Wrap(
              spacing: 8,
              children: [
                for (final c in _categories)
                  FilterChip(
                    label: Text(c['name'] ?? ''),
                    selected: _selectedCategories.contains(c['publicId']),
                    selectedColor: colors.lightBlue100,
                    onSelected: (on) => setState(() {
                      if (!on) {
                        _selectedCategories.remove(c['publicId']);
                      } else if (_selectedCategories.length < 5) {
                        _selectedCategories.add(c['publicId']);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.lightBlue700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(_saving ? 'Saving...' : (_doctor == null ? 'Create profile' : 'Save profile'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (_doctor != null) ..._documentSection(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  List<Widget> _documentSection() {
    return [
      const SizedBox(height: 28),
      const Text('Verification documents', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      const Text('Upload clear photos (JPG / PNG, up to 5 MB). Only you and the admin can see them.',
          style: TextStyle(fontSize: 12, color: colors.secondaryText)),
      const SizedBox(height: 8),
      for (final d in _documents)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.insert_drive_file_outlined, color: colors.lightBlue700),
          title: Text(documentTypes[d['documentType']] ?? d['documentType'] ?? ''),
          subtitle: Text('Uploaded ${formatDateTime(d['uploadedAt'])}'),
          trailing: StatusChip(d['verificationStatus'] ?? 'PENDING'),
        ),
      for (final type in documentTypes.entries)
        OutlinedButton.icon(
          onPressed: _uploading ? null : () => _addDocument(type.key),
          icon: const Icon(Icons.upload_file),
          label: Text('Upload ${type.value.toLowerCase()}'),
        ),
    ];
  }
}
