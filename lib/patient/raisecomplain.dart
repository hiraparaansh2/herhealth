import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_error.dart';
import 'package:herhealth/services/complaint_api.dart';
import 'package:herhealth/widgets/common.dart';

/// Sends a complaint to the backend; admins reply from the admin panel.
class raisecomplain extends StatefulWidget {
  const raisecomplain({super.key});

  @override
  State<raisecomplain> createState() => _raisecomplain();
}

class _raisecomplain extends State<raisecomplain> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();

  // Ids must match the backend's accepted reasons.
  static const List<Map<String, String>> _complaintReasons = [
    {'id': 'doctor_late', 'label': 'Doctor was late / Unavailable'},
    {'id': 'wrong_prescription', 'label': 'Incorrect Prescription'},
    {'id': 'payment_issue', 'label': 'Payment or Refund Issue'},
    {'id': 'app_glitch', 'label': 'Technical or App Glitch'},
    {'id': 'poor_behaviour', 'label': 'Unprofessional Conduct'},
    {'id': 'other', 'label': 'Other Reason'},
  ];

  String? _selectedReason;
  bool _submitting = false;

  Future<void> _submitComplaint() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await ComplaintApi.create(reason: _selectedReason!, description: _descriptionController.text.trim());
      if (!mounted) return;
      showSnack(context, 'Complaint submitted. Our team will get back to you.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showSnack(context, apiErrorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: Colors.grey[100],
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Raise a Complaint',
          style: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'We are here to help.',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colors.black),
              ),
              const SizedBox(height: 8),
              Text(
                'Please provide details about your issue below so we can resolve it quickly.',
                style: TextStyle(fontSize: 15, color: Colors.grey[600]),
              ),
              const SizedBox(height: 30),
              const Text('Reason for Complaint', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedReason,
                hint: const Text('Select a reason'),
                decoration: inputDecoration,
                items: _complaintReasons
                    .map((r) => DropdownMenuItem<String>(value: r['id'], child: Text(r['label']!)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedReason = value),
                validator: (value) => value == null ? 'Please select a reason' : null,
              ),
              const SizedBox(height: 24),
              const Text('Detailed Description', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                maxLength: 2000,
                decoration: inputDecoration.copyWith(hintText: 'Explain the issue in detail...'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Description cannot be empty';
                  if (value.trim().length < 10) return 'Please provide more details (min 10 characters)';
                  return null;
                },
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submitComplaint,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.pink400,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text(
                          'Submit Complaint',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
}
