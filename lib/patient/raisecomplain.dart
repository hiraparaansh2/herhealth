import 'dart:io';
import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:image_picker/image_picker.dart';

class raisecomplain extends StatefulWidget {
  const raisecomplain({super.key});

  @override
  State<raisecomplain> createState() => _raisecomplain();
}

class _raisecomplain extends State<raisecomplain> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();

  // Dynamic Array for Dropdown Menu
  final List<Map<String, dynamic>> _complaintReasons = [
    {'id': 'doctor_late', 'label': 'Doctor was late / Unavailable'},
    {'id': 'wrong_prescription', 'label': 'Incorrect Prescription'},
    {'id': 'payment_issue', 'label': 'Payment or Refund Issue'},
    {'id': 'app_glitch', 'label': 'Technical or App Glitch'},
    {'id': 'poor_behaviour', 'label': 'Unprofessional Conduct'},
    {'id': 'other', 'label': 'Other Reason'},
  ];

  String? _selectedReason;
  File? _selectedFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (picked != null) {
      final file = File(picked.path);
      final fileSizeInMb = (await file.length()) / (1024 * 1024);

      if (fileSizeInMb > 5) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File exceeds the 5MB limit. Please choose another.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
      setState(() {
        _selectedFile = file;
      });
    }
  }

  void _submitComplaint() {
    if (_formKey.currentState!.validate()) {
      // Mock Submission logic (Removed API call)

      // Simulate creating the payload
      final Map<String, dynamic> submissionData = {
        'reason_id': _selectedReason,
        'description': _descriptionController.text.trim(),
        'has_attachment': _selectedFile != null,
        'timestamp': DateTime.now().toIso8601String(),
      };

      print("Submitting Complaint: $submissionData");

      // Show Success Message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complaint submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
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
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please provide details about your issue below so we can resolve it quickly.',
                style: TextStyle(fontSize: 15, color: Colors.grey[600]),
              ),
              const SizedBox(height: 30),

              // Reason Dropdown
              const Text(
                'Reason for Complaint',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedReason,
                hint: const Text('Select a reason'),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: _complaintReasons.map((reason) {
                  return DropdownMenuItem<String>(
                    value: reason['id'],
                    child: Text(reason['label']),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedReason = value;
                  });
                },
                validator: (value) => value == null ? 'Please select a reason' : null,
              ),
              const SizedBox(height: 24),

              // Description Box
              const Text(
                'Detailed Description',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: 'Explain the issue in detail...',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Description cannot be empty';
                  }
                  if (value.trim().length < 10) {
                    return 'Please provide more details (min 10 characters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Attachment UI
              const Text(
                'Attachment (Optional)',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickImage,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _selectedFile == null ? Icons.cloud_upload_outlined : Icons.check_circle,
                        color: _selectedFile == null ? Colors.grey[600] : Colors.green,
                        size: 40,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedFile == null ? 'Tap to upload screenshot or file' : 'File attached',
                        style: TextStyle(
                          color: _selectedFile == null ? Colors.grey[700] : Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (_selectedFile != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _selectedFile!.path.split('/').last,
                          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_selectedFile != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedFile = null;
                      });
                    },
                    icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                    label: const Text('Remove File', style: TextStyle(color: Colors.red)),
                  ),
                ),
              const SizedBox(height: 40),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _submitComplaint,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.pink400, // Fixed color reference
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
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
