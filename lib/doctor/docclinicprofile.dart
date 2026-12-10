import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_error.dart';
import 'package:herhealth/services/category_api.dart';
import 'package:herhealth/services/doctor_api.dart';
import 'package:herhealth/services/models.dart';
import 'package:herhealth/widgets/common.dart';

/// Doctor's professional profile (stored in the backend). Patients only find doctors who have one.
class docclinicprofile extends StatefulWidget {
  const docclinicprofile({super.key});

  @override
  State<docclinicprofile> createState() => _docclinicprofileState();
}

class _docclinicprofileState extends State<docclinicprofile> {
  final _formKey = GlobalKey<FormState>();
  final _specialization = TextEditingController();
  List<String> _categoryOptions = const [];
  final _qualification = TextEditingController();
  final _experience = TextEditingController();
  final _fee = TextEditingController();
  final _clinicName = TextEditingController();
  final _clinicAddress = TextEditingController();
  final _city = TextEditingController();
  final _languages = TextEditingController();
  final _bio = TextEditingController();
  bool _available = true; // the doctor's own toggle
  bool _hiddenByAdmin = false; // set by an admin; not editable here
  bool _loading = true;
  bool _saving = false;
  bool _exists = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
    CategoryApi.activeNames().then((names) {
      if (mounted) setState(() => _categoryOptions = names);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    for (final c in [_specialization, _qualification, _experience, _fee, _clinicName, _clinicAddress, _city, _languages, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final Doctor? d = await DoctorApi.myProfile();
      if (d != null) {
        _exists = true;
        _specialization.text = d.specialization;
        _qualification.text = d.qualification ?? '';
        _experience.text = d.experienceYears?.toString() ?? '';
        final fee = d.consultationFee;
        // Keep paise: 499.5 must not be shown (and re-saved) as 500.
        _fee.text = fee == null ? '' : fee.toStringAsFixed(fee == fee.truncateToDouble() ? 0 : 2);
        _clinicName.text = d.clinicName ?? '';
        _clinicAddress.text = d.clinicAddress ?? '';
        _city.text = d.city ?? '';
        _languages.text = d.languages ?? '';
        _bio.text = d.bio ?? '';
        _available = d.available;
        _hiddenByAdmin = d.hiddenByAdmin;
      }
    } catch (e) {
      _loadError = apiErrorMessage(e);
    }
    if (mounted) setState(() => _loading = false);
  }

  String? _blankToNull(String s) => s.trim().isEmpty ? null : s.trim();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await DoctorApi.saveMyProfile({
        'specialization': _specialization.text.trim(),
        'qualification': _blankToNull(_qualification.text),
        'experienceYears': int.tryParse(_experience.text.trim()),
        'consultationFee': double.tryParse(_fee.text.trim()),
        'clinicName': _blankToNull(_clinicName.text),
        'clinicAddress': _blankToNull(_clinicAddress.text),
        'city': _blankToNull(_city.text),
        'languages': _blankToNull(_languages.text),
        'bio': _blankToNull(_bio.text),
        'available': _available,
      });
      if (!mounted) return;
      _exists = true;
      showSnack(context, 'Profile saved. Patients can now find you.');
    } catch (e) {
      if (mounted) showSnack(context, apiErrorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(TextEditingController c, String label,
      {bool required = false, TextInputType? keyboard, int maxLines = 1, int? maxLength, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        maxLines: maxLines,
        maxLength: maxLength,
        decoration: InputDecoration(labelText: required ? '$label *' : label, border: const OutlineInputBorder()),
        validator: validator ?? (required ? (v) => (v == null || v.trim().isEmpty) ? '$label is required' : null : null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        foregroundColor: colors.white,
        title: const Text('Clinic Profile'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? ErrorState(message: _loadError!, onRetry: _load)
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (!_exists)
                        const Card(
                          color: colors.lightBlue50,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Text('Fill in your profile so patients can find and book you.'),
                          ),
                        ),
                      const SizedBox(height: 8),
                      _field(_specialization, 'Specialization', required: true, maxLength: 100),
                      if (_categoryOptions.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _categoryOptions
                                .map((c) => ChoiceChip(
                                      label: Text(c),
                                      selected: _specialization.text.trim().toLowerCase() == c.toLowerCase(),
                                      onSelected: (_) => setState(() => _specialization.text = c),
                                    ))
                                .toList(),
                          ),
                        ),
                      _field(_qualification, 'Qualification', maxLength: 200),
                      _field(_experience, 'Years of experience', keyboard: TextInputType.number, validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        final n = int.tryParse(v.trim());
                        return (n == null || n < 0 || n > 70) ? 'Enter a number between 0 and 70' : null;
                      }),
                      _field(_fee, 'Consultation fee (₹)',
                          keyboard: const TextInputType.numberWithOptions(decimal: true), validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        final n = double.tryParse(v.trim());
                        return (n == null || n < 0) ? 'Enter a valid amount' : null;
                      }),
                      _field(_clinicName, 'Clinic name', maxLength: 150),
                      _field(_clinicAddress, 'Clinic address', maxLength: 255),
                      _field(_city, 'City', maxLength: 100),
                      _field(_languages, 'Languages (e.g. English, Hindi)', maxLength: 150),
                      _field(_bio, 'About you', maxLines: 4, maxLength: 1000),
                      SwitchListTile(
                        value: _available,
                        onChanged: (v) => setState(() => _available = v),
                        title: const Text('Accepting new appointments'),
                        subtitle: _hiddenByAdmin
                            ? const Text('Your profile is currently hidden by an admin. Please contact support.')
                            : null,
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                        child: _saving
                            ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Save profile', style: TextStyle(fontSize: 16)),
                      ),
                    ],
                  ),
                ),
    );
  }
}
