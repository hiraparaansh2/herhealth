import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class medicineitem {
  TextEditingController nameController;
  TextEditingController dosageController;
  TextEditingController durationController;

  medicineitem({
    required this.nameController,
    required this.dosageController,
    required this.durationController,
  });
}

class docprescriptions extends StatefulWidget {
  final String? patientName;
  final String? patientId; // Good practice to have the patient's user ID

  const docprescriptions({
    super.key,
    this.patientName,
    this.patientId,
  });

  @override
  State<docprescriptions> createState() => docprescriptionsstate();
}

class docprescriptionsstate extends State<docprescriptions> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController patientnameController = TextEditingController();
  final TextEditingController diagnosisController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final List<medicineitem> medicineList = [];

  final RegExp dosagePattern = RegExp(r'^[0-9]+-[0-9]+-[0-9]+$');
  final RegExp durationPattern = RegExp(r'^[1-9][0-9]*\s*(days?|weeks?|months?)$', caseSensitive: false);

  bool _isSaving = false; // Loading state for API

  @override
  void initState() {
    super.initState();
    if (widget.patientName != null) {
      patientnameController.text = widget.patientName!;
    }
    addMedicineRow();
  }

  void addMedicineRow() {
    setState(() {
      medicineList.add(
        medicineitem(
          nameController: TextEditingController(),
          dosageController: TextEditingController(),
          durationController: TextEditingController(),
        ),
      );
    });
  }

  void removeMedicineRow(int index) {
    if (medicineList.length > 1) {
      setState(() {
        medicineList[index].nameController.dispose();
        medicineList[index].dosageController.dispose();
        medicineList[index].durationController.dispose();
        medicineList.removeAt(index);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one medicine row is required.')),
      );
    }
  }

  // --- API INTEGRATION: Save to Firebase Firestore ---
  Future<void> handleSavePrescription() async {
    if (formKey.currentState?.validate() ?? false) {
      setState(() {
        _isSaving = true; // Start loading spinner
      });

      try {
        final doctorId = FirebaseAuth.instance.currentUser?.uid ?? 'unknown_doctor';

        final List<Map<String, String>> medicinesData = medicineList.map((item) {
          return {
            'medicine': item.nameController.text.trim(),
            'dosage': item.dosageController.text.trim(),
            'duration': item.durationController.text.trim(),
          };
        }).toList();

        final Map<String, dynamic> prescriptionPayload = {
          'doctorId': doctorId,
          'patientId': widget.patientId ?? 'unknown_patient', // Optional but recommended
          'patientName': patientnameController.text.trim(),
          'diagnosis': diagnosisController.text.trim(),
          'medicines': medicinesData,
          'notes': notesController.text.trim(),
          'timestamp': FieldValue.serverTimestamp(), // Firestore timestamp
          'date': DateTime.now().toIso8601String(),
        };

        // Saving to Firestore Collection "prescriptions"
        await FirebaseFirestore.instance
            .collection('prescriptions')
            .add(prescriptionPayload);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Prescription saved successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(prescriptionPayload);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save prescription: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false; // Stop loading spinner
          });
        }
      }
    }
  }

  @override
  void dispose() {
    patientnameController.dispose();
    diagnosisController.dispose();
    notesController.dispose();
    for (var item in medicineList) {
      item.nameController.dispose();
      item.dosageController.dispose();
      item.durationController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Colors.lightBlue,
        elevation: 0,
        title: const Text(
          'Prescription',
          style: TextStyle(
            fontSize: 25,
            color: Colors.black,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SafeArea(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    children: [
                      const Text(
                        'patient name',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.lightBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: patientnameController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter patient name';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: 'patient name',
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'diagnosis',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.lightBlue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: diagnosisController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter diagnosis';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: 'enter diagnosis',
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'medicines',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.lightBlue,
                            ),
                          ),
                          InkWell(
                            onTap: addMedicineRow,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.add, size: 16, color: Colors.black),
                                  SizedBox(width: 4),
                                  Text(
                                    'add medicines',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.lightBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Container(
                              color: Colors.grey.shade100,
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                              child: const Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      'Medicine',
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Dosage',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Duration',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  SizedBox(width: 28),
                                ],
                              ),
                            ),
                            const Divider(height: 1, thickness: 1),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: medicineList.length,
                              separatorBuilder: (context, index) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final item = medicineList[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: TextFormField(
                                          controller: item.nameController,
                                          style: const TextStyle(fontSize: 13),
                                          decoration: InputDecoration(
                                            hintText: 'Medicine name',
                                            hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                                            isDense: true,
                                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                            errorStyle: const TextStyle(fontSize: 10, height: 1.1),
                                            border: InputBorder.none,
                                          ),
                                          validator: (val) {
                                            if (val == null || val.trim().isEmpty) {
                                              return 'Enter medicine';
                                            }
                                            if (val.trim().length < 2) {
                                              return 'Min 2 chars';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        flex: 2,
                                        child: TextFormField(
                                          controller: item.dosageController,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontSize: 13),
                                          decoration: InputDecoration(
                                            hintText: '1-0-1',
                                            hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                                            isDense: true,
                                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                            errorStyle: const TextStyle(fontSize: 10, height: 1.1),
                                            border: InputBorder.none,
                                          ),
                                          validator: (val) {
                                            if (val == null || val.trim().isEmpty) {
                                              return 'Required';
                                            }
                                            final trimmed = val.trim();
                                            if (!dosagePattern.hasMatch(trimmed)) {
                                              return 'Use 1-0-1';
                                            }
                                            if (trimmed == '0-0-0') {
                                              return 'Invalid dose';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        flex: 2,
                                        child: TextFormField(
                                          controller: item.durationController,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontSize: 13),
                                          decoration: InputDecoration(
                                            hintText: 'days',
                                            hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                                            isDense: true,
                                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                            errorStyle: const TextStyle(fontSize: 10, height: 1.1),
                                            border: InputBorder.none,
                                          ),
                                          validator: (val) {
                                            if (val == null || val.trim().isEmpty) {
                                              return 'Required';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: IconButton(
                                          icon: Icon(
                                            Icons.remove_circle_outline,
                                            size: 20,
                                            color: medicineList.length > 1
                                                ? Colors.red.shade400
                                                : Colors.grey.shade300,
                                          ),
                                          onPressed: () => removeMedicineRow(index),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'notes',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.lightBlue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: notesController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Enter notes (optional)',
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : handleSavePrescription,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightBlue,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.black,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Save Prescription',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}